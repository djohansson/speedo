# The ocean

An open sea, in place of a model's ground plane or alone ([plan](../ocean-plan.md)): what is built of it so far.

## The simulation

The waves are random but deterministic: the same settings and the same time give the same sea. They are Tessendorf's FFT
synthesis over spectra from oceanography, as Horvath ("Empirical Directional Wave Spectra for Computer Graphics", 2015) lays
them out. `world/ocean.h` holds the sea's state (the wind, fetch, depth, swell, choppiness and chop), the spectrum's
parameters and statistics, and what the waves' functions take of them (`OceanWaves`: `WavesOf`, `SetTime`); `gfx/ocean.h`
holds the look's settings beside it (`ocean::Waves::sea` is world's) and what the gpu gets (`OceanData`, whose first member
is the `OceanWaves`). `world/shaders/waves.h` holds the waves' pure functions and `shaders/ocean.h` the look's (in gfx's
shared module, `gfx/shaders/shared.slang`), which both the gpu's kernels (`ocean.slang`) and the cpu's checks
(`src/tools/oceankernels.slang`) import. world's folder holds the slang
gpu and cpu share (`sea.h`, `waves.h`, declared with asset's `shared.h`, the macros that declare a struct's fields alike
in C++ and slang); C++ includes them by their paths from `src` (`<world/shaders/sea.h>`) and slang imports world's module
(`import world.shaders;`: docs/notes/layering.md, "Shaders"), and the shader watcher fingerprints both too.

- **Cascades.** Four square patches of 256 texels each way (`ocean::kCascadeSizes`), each holding a band of wave numbers
  (`OceanWaves::bandLow`, `bandHigh`). A band ends 6 of the finer cascade's steps up, where its coarse steps would draw its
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
- **Chop.** JONSWAP's one alpha is fitted to the energy at the peak, and its tail leaves the waves that ride the dominant
  ones low and round. The wind sea's short waves hold `Waves::chop` times JONSWAP's energy (`OceanChop`: from 2 to 4 peak
  frequencies smoothly, and on), so the sea is crowded with sharp crests. It is a look, not a measurement: 1 is JONSWAP's
  own, which the checks against the measured slopes and the Beaufort table's heights are at. The cpu's integrals take it
  as the gpu's spectrum does (`ocean::SlopesOver`, `JonswapVariance`), so the lobe, the sky's sea, the whitecaps'
  threshold and the spray's bound follow it.
- **Amplitudes.** A texel's initial amplitude h0 is complex normal (pcg3d on the texel and cascade, then Box-Muller), its
  mean square half the spectrum's integral over its cell within the cascade's band (`OceanAmplitude2`, 8 points each way):
  the spectrum at the cell's middle alone, with the band's circle cutting the coarse cascades' cells about the peak, made
  the sea's variance depend on where the texels fell, and so on the wind's direction. `ComputeOceanSpectrum` writes each texel's h0 and its mirror's conjugate, and runs only when the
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
  (`SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE` and after) and makes their mips, all the images' together, a level at a time (`Image::GenerateMips` of a list: a barrier a level for them all; an image at a time, a barrier each level of each, left the gpu idle). The displacement has two images by the
  frame's parity, the last frame's kept for the motion vectors. The slopes' moments are kept besides the slopes, and the
  displacement's w is its divergence squared, so the mips average them into the slopes' and the divergence's variances.
- **On the cpu.** `world::ocean::Sea` (`world/sea.h`) makes the same surface for what rides it, on the server too: the
  kernels of `world/sea.slang` call `waves.h`'s functions and are compiled to C++ by slang's c++ target at build time
  (`sea.generated.cpp`), with `SLANG_LLVM` defined so that the prelude's math (`F32_sin`, `F32_pow`, ...) is declared,
  not the platform's libm: `world/slangmath.cpp` defines it with core's correctly rounded functions, so the cpu's sea is
  the same to the bit everywhere. A kernel's group is one thread, a row, a column or a query, and its groups run on the
  executor (`ForEach`). Its cascades hold the central texels of the gpu's spectra, fewer of them each way if it likes
  (the same waves up to that many's Nyquist frequency), and it reads a place as the gpu's surface's vertices do
  (`OceanDisplacementAt`, bilinearly). A point's height inverts the horizontal displacement by fixed-point steps from
  the point, the place less its displacement (assettest reports how far 2, 4 and 8 leave it).
  The gpu's surface (`SPEEDO_OCEAN_DUMP`) agrees with it to the half floats' rounding but in the finest cascade: a
  wave's whole frequency (`OceanPhase`'s n, up to about 4e5) takes 19 of a float's 24 bits there, and the gpu's
  relaxed math rounds a few texels' to the next, which drift from the cpu's by the time over the sea's period
  (`assettest --ocean-dump`).

## The surface

The sea is the scene's, not a model's: drawn with a model installed or with none (`FrameInputs::ocean`,
`Scene::SetGround`), where it is asked for (`SPEEDO_OCEAN=1`, the Environment window's Ocean) or a model is made for it
(its glTF scene names its water line: the client's conditions for it, `ReadModelConditions`); else the ground plane, the
default. Under a model it is where the ground plane would be (`ModelGround::kOcean`: the model gets no ground
triangles), at its water line where it says where the sea is (`ModelDesc::waterLine`, a glTF scene's extras'
`waterLine`, as OceanPier.gltf's 0, its posts going down 6 m to its floor), else under its lowest point, which is then its
floor (`ModelDesc::floor`), as the sea level; alone, at the origin's height. Its material is
the scene's too, in the slot after the model's (`FrameInputs::oceanMaterialSlot`). It has no vertex or index buffer: a
vertex is made from its index (`OceanPlaceVertex`), by the vertex stage and by the visibility buffer's shading alike; with
no model the passes that draw it bind the default buffers in the model's place.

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
  material is a dielectric of seawater's index of refraction (`ocean::kSeaWaterIndex`), its base color the water's
  (below, as the vertex color), lit as any surface but for its specular's Fresnel term, which is Fresnel's own and not
  Schlick's fit of it: water's reflectance straight on is so low that the fit's rise toward grazing misses (a quarter
  under at 50 degrees from the normal, a seventh over at 80), and most of the sea's light is the sky's mirrored. Under a
  light it is Fresnel's at the facet's angle (`SpecularFresnel`); under the environment the lobe's integral of it,
  tabulated by the roughness and the eye's angle beside the split sum's terms (`kEnvironmentBrdfSea`, the Environment
  BRDF texture's third channel), since no one angle's Fresnel is a rough lobe's. Its roughness is the pixel's own (below).
- **The lobe** (Bruneton et al. 2010): what a pixel doesn't resolve is its roughness, so the waves are geometry near, normals
  farther and a rough mirror toward the horizon, with no seam. Its slopes' covariance (along x and z, and across) is each
  cascade's the footprint averages away and the waves' shorter than the finest cascade's. A cascade's is its texels' (the
  moments' mean squares and product of the slopes less the mean slopes', filtered as the slopes are), counted from a
  footprint a texel across and whole from two: under a texel the filter averages no texels, and that difference is the
  spread of the texel's corners by where in the texel the place is, none at its center. What a footprint within a texel
  averages away is the slopes' own change across it: their differences a texel apart each way, by the footprint's two sides
  in texels (each at most one), every cascade's summed, a twelfth of the change squared (a field going evenly across a
  pixel). So a glint narrower than a pixel is as bright as the share of the pixel it covers wherever in it a sample falls,
  and holds still under the upscaler's jitter. The shorter waves' are Elfouhaily et al. 1997's short waves past the finest
  band, integrated on the cpu by the wind (`ocean::UnresolvedSlopeVariance`), along the wind and across it by their
  spreading function (`OceanData::surface`'s z the variance both ways, w how much more of it is along the wind). JONSWAP's
  tail, which the cascades end on, is too thin there to meet Cox and Munk's measured slopes, the more so the stronger the
  wind; Elfouhaily's short waves were made to meet them, and a swell has none. Each principal direction's variance
  makes Beckmann's alpha, held as KHR_materials_anisotropy holds a stretched lobe (`OceanLobe`: the roughness across,
  the strength that stretches it along the larger variance), so the sun's glitter stretches along the wind as Cox and
  Munk's did. The lights' glitter is Beckmann's lobe of those alphas, kept by Smith's height correlated masking
  (`BaseLobe`: `OceanLobeDistribution`, `OceanLobeSeen`, the reference's own): the sea's slopes are Gaussian, and GGX's
  of the same alphas has tails far longer (of a lobe of alpha 0.25 a fifth of its facets are steeper than 0.5, under a
  fiftieth of Beckmann's), which is glitter wide of the sun's path and across from it that the sea doesn't send. In
  that masking the eye's share of the facets is the lobe's, since the waves a pixel resolves hide each other from the
  eye as geometry; nothing hides them from the light, so the light's share is the whole sea's slopes'
  (`OceanData::slopeVariance`, about the pixel's normal): the sea's own shadow on its glitter, which under a sun low
  over the water takes the most from the facets of the waves' sides away from it. The environment's reflection takes
  the alphas as GGX's still (its filtered mips, and its reflectance's table). It is reflected about the normal leaned
  as the facets the eye sees lean on the mean (`ReflectionNormal`, `OceanSeenSlope`): by the slopes the stretch adds
  along it, each facet counted by the area it shows the eye. The glTF anisotropy's bend goes by the strength alone,
  which is whole for a mirror stretched to a hair: it would take a calm sea's reflection's normal a third of the way
  toward the eye for a lobe a hundredth wide, and turn with the stretch's direction, which under next to no variance is
  any. Far off, a rough sea reflects less of the sky at grazing angles than a mirror (the facets it shows face the eye,
  at steeper angles, and mask each other), as Bruneton's mean Fresnel has it, so the far sea is darker than the sky
  over it; the sun's glitter widens toward the eye.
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
  with the sun overhead. At other angles, under each punctual light (`OceanWaterAngles`), its two parts, pure water's
  and the particles' (`ocean::WaterLightOf`), each go by their own phase function at the angle between the light's and
  the eye's ways under the surface, over its value straight back: single scattering in which the light the particles
  send on forward counts as not scattered (Gordon's quasi single scattering, which the fit straight down is too). The
  light scattered many times is spread wider than the phase functions, so a view across the light's way sees more of it:
  a share of the light straight back that grows with the water's single scattering albedo, by the sine squared of that
  angle (`ocean::kScatteredManyTimes`, fitted to the checks' Monte Carlo run for the types' waters). All of it is slanted
  as single scattering is (over the sum of those ways' cosines), times what Fresnel's lets in at the light's angle; per
  color, as the color weighs the wavelengths (`OceanData::waterPure`, `waterMany`). Toward a low sun the default water
  gives about twice the light that one color for every angle would show. The eye sees into the water through the facet
  it sees on the mean (`OceanSeenNormal`: the pixel's normal leant toward the eye as the facets its lobe shows it are,
  `OceanSeenSlope`), under the sun and under the sky alike: along the horizon that is the waves' sides toward it,
  through which it looks farther along under the surface than through a flat sea. The water is lit as a whole, as
  Bruneton et al. 2010 light it, not through each facet's plane, so the waves' sides away from the light keep their
  color (the traced shadows take the sea as lit from behind, as they do diffuse transmission, and trace those sides).
  What a far light (the sun's, the moon's) comes in through is the sea's surface as the water smooths it
  (`OceanWaterLight`): the light seen at a point was scattered within the light's reach of it (`OceanData::water`'s a:
  one over the absorption and backscattering, the colors' mean by their luminance), so it came in through a surface
  about that wide, over where the light the eye sees came down (from the eye's way under the facet, at the mean of how
  far along it that light comes from, back along the light's way). `OceanSmoothAt` gives that surface from the
  cascades: its normal by their slopes' mips at that width (no narrower than half the reach, or the pixel), and the
  slopes the width averages away as their covariance, as the lobe's is made (a cascade whose patch is no wider all of
  it, by its moments' last mip). Those shorter waves are a lobe of facets the light comes in through (`OceanWaterLit`):
  five slopes along the light's azimuth (Gauss and Hermite's nodes of their deviation there), each taking the light by
  the area it shows it, letting it in by Fresnel's at its own angle and bending it its own way, the lobe shadowed as a
  whole. A facet that leans toward a low sun takes more of its light, lets more of it in and sends it on flatter,
  nearer the eye's way out, where the particles scatter many times as much: a rough sea under a low sun gives back much
  more than a flat one, most toward the sun, and the water behind a crest that faces the sun glows. The light by angle
  stays a flat sea's form, which reads high where either way lies far from the surface's normal under it (past 60
  degrees: a flat sea's refraction never sends the light so, a few of a lobe's facets do). A light near takes the mean
  surface, flat. It applies to the water's share of the diffuse (`Surface::sea`, the foam's apart). The sky's light
  takes its mean over a sky alike in every direction, weighted by the directions' cosines (`OceanWaterSky`), seen
  through that facet too: linear in the two coefficients, it is three functions of the eye's way's cosine under the
  surface alone, tabulated by quadrature (`kOceanWaterSky`), which the sky's irradiance takes for the water in place of
  its color straight down. The sea rays see still take its light straight down.
- **Whitecaps and foam** (Dupuy and Bruneton 2012, the foam kept as the water carries it). The waves longer than the
  whitecap scale (`OceanData::whitecapWaveNumber`, by default a little over 8.8 m, where the third cascade's band begins; no shorter than
  a seventh of the wind sea's peak wavelength, `ocean::kPeakLengthsPerWhitecapScale`, since the waves that break are the
  dominant waves' kin and a storm's sea doesn't break at a breeze's scale) break where
  each cascade's own Jacobian of them is under a threshold (`OceanData::whitecapThreshold`): of at most the first
  `SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT` cascades, those whose bands hold any (`OceanBreaks`). The shorter ones don't,
  since their whitecaps, scattered over the sea with no longer crests gathering them, read as specks; the finest cascade's
  break without the air that whitens them.
  - *The scale's cut.* A scale inside a cascade's band (`OceanWhitecapCut`) splits it: that cascade's whitecaps take its
    derivatives' two fields of the waves longer than the scale only, which `ComputeOceanRows` and `ComputeOceanColumns`
    transform in a group row of their own after the cascades' and resolve into one more image
    (`SHADER_TYPES_OCEAN_WHITECAP_TEXTURE`); the other cascades' whitecaps take their own derivatives. A scale on a band's
    end cuts none and costs nothing more (`ocean::SetWaves` puts one within a hair of it on it).
  - *Kept.* Each foam cascade's texel keeps its last whitecap (`gOceanBreaks`, `OceanBreakPack`): the steps of the time
    (1/16 s) since it, up to `SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS` (16 s), how many steps it ran (gaps of up to
    `SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS` bridged) and how old the texel's foam was as it began. `ComputeOceanFoamRows` and
    `ComputeOceanFoamColumns` transform the Jacobian's two fields (of the waves longer than the scale) at each step the
    frame takes (at most `SHADER_TYPES_OCEAN_FOAM_STEP_COUNT`, catching up after a jump; after a reset from none 16 s back),
    so the same steps make the same foam however the frames took them. A texel is a point of the water: its foam moves,
    stretches and squeezes with the waves. What it covers (`OceanFoamCover`) fades by 1/e over the cascade's life
    (`ocean::FoamLife`, a period of its waves), to none at 16 s, apart by age: young, middle, old, and the fresh (the
    young's first quarter of a life, the wake just behind the whitecap).
  - *Cover at the frame's time.* The columns pass and the Ocean Foam Images pass (the texels into images with mips) run on
    every frame the time moves, with no steps on most, so the cover follows the waves smoothly rather than at the steps. A
    new whitecap's foam arrives over the time the cascade's breaking waves (`OceanData::breakingSpeeds`, g over the band's
    frequency, `ocean::BreakingSpeed`) take to cross a texel, in place of the texel's prior foam: a coarse texel's foam
    would otherwise appear whole, its filter showing it ahead of the front.
  - *At a pixel* (`OceanPixelAt`), per foam cascade and copy: the whitecap now (`OceanWhitecaps` of the cascade's own
    Jacobian over a footprint at least `kOceanWhitecapBlur` texels across, with the divergence's variance that footprint
    averages away, taken as a sea alike every way whose share has a closed form, `OceanWhitecapShares`: no softer, or a
    crest that comes near the threshold without crossing it would carry foam its texels never keep) and the kept foam
    faded since its last step (`OceanData::foamAge`), the middle's and the old's sampled spread over a few texels and streaked along the wind, so
    foam spreads and thins as it ages; all at a place moved by noise (`OceanFoamRagged`, and for a coarse cascade one of
    its texels' size, `OceanFoamRaggedTexels`, so its texels' corners don't show), so edges are ragged. Foam where any
    cascade's is.
  - *Gathered* (`OceanFoamGathered`). The waves too short to break (shorter than the whitecap scale, but the finest cascade's
    ripples) move the foam's shares: up where they squeeze the surface, at their crests, down in their troughs, each
    share's normal quantile moved by `kOceanFoamCrests` times their displacement's divergence over the footprint. The
    divergence is normal, of a variance the cpu knows (`OceanData::shorterDivergence`), so each share's mean over the sea
    is kept, whatever of the waves a footprint averages away. Only foam thick enough is gathered (`kOceanFoamGatherShares`):
    the thin foam far from any breaker stays as the wind drew it, or each crest passing it would make a patch that comes
    and goes. What the crests gather of the lace and the streaks over their own shares is dense foam there. So foam lies
    along the small crests and tears open between them, and goes with them, instead of fading through a fixed texture.
  - *Breakers.* A whitecap is whole at its front, a band `kOceanFoamFront` of its breaking waves' length deep where the
    surface just downwind isn't a whitecap yet (the crest collapsing); behind it, in the rest of the whitecap and its fresh
    foam, the wake: `kOceanFoamWake` of it dense foam breaking into clumps, the rest lace, swirling.
  - *Lead* (`OceanData::breakLead`, the Break lead setting). A foam cascade's texels, and the spray's bursts with them, are
    drawn the way its breaking waves go in that time downwind of where they are kept: the white water of a breaker spills
    down the wave's front and rides on with it, and foam drawn where the crest folded is behind the crest by the time it
    shows.
  - *Drawn by the wind* (`OceanFoamDrawn`, from 12 to 28 m/s, or at least as much as the Trail streaks setting asks,
    `OceanData::foamTrailStreaks`, which gives a calmer sea its streaks): the young foam past its fresh part and the aged foam turn
    into streaks (`OceanLace` drawn out: cells far longer along the wind along a meandering way, gathered into windrows
    that churn, blurring as they fade), the aged foam's lookups spread further along the wind; the streaks give way to new
    foam over them. The foam's texture is as much larger as the whitecap scale is over 8.8 m
    (`kOceanFoamTextureScale`), so a storm's breakers have larger clumps and eddies.
  - *Texture* (`OceanFoam`, at the undisplaced place, so it moves and stretches with the water). The dense share dissolves
    through five octaves of Perlin noise down to a few centimeters, stretched along the wind (`OceanFoamDetail`): foam
    where the noise is under the level whose share the dense share is (a normal's quantile), softly, the octaves the
    footprint can't resolve taken as variance, so a pixel's mean is the share at any distance. Thick foam is whole but
    for pinholes; as it fades it breaks into clumps and wisps with soft edges. The lace is thin threads where a bent,
    wrinkled noise crosses 0 (`OceanLace`, two scales), in patches the same dissolve cuts from its share, wider where it is
    denser, and swirling: the noises' gradients turn (Perlin and Neyret 2001's flow noise). It blocks part of the light.
  - *Bubbles*: under the whitecaps and their young foam (spread), the water's light goes toward that of water with the
    bubbles' backscattering (`ocean::BubbleWaterColor`): the turquoise after a whitecap, gone quickly as they rise (both
    squared).
  - *Calibration.* The cpu finds the threshold (`ocean::WhitecapThreshold`) so that the foam covers the share of the sea
    Monahan and O'Muircheartaigh 1980 measured by the wind (3.84e-6 U^3.41, a fraction), times the Foam setting. Per foam
    cascade (`ocean::BandFoamOf`, of its band up to the scale): the share of its area under the threshold now, and how
    often a point's whitecap ends (Rice's formula) times the foam it leaves; foam where any cascade's is. A
    band's derivatives are Gaussian, their covariances and their rates' from its spectrum's slope variance, frequency and
    directions (`ocean::SlopesOver`: the spreads' mean cosines and sines of twice and four times the angle from the wind, in
    closed form). The Jacobian is (1 + X/2)^2 - Y^2 - Dxz^2 (X the divergence, Y half Dxx - Dzz), and its tail is integrated
    by Simpson's rule over X (spaced exponentially out from where (1 + X/2)^2 meets the threshold, near which it lies) and
    at each X around the circle of Y and Dxz on which J is at the threshold, out from it in closed form (Mills's ratio,
    `core::ErfcScaled`). The threshold is bisected, then found by the false position (Illinois's) on the coverage's log.
  - The shares are of the surface as the waves move it, each part by its Jacobian, which is what a view from above sees and
    photographs of the sea measure. Near, the surface is foam or not; far off, a pixel's share is the sea's. Foam is lit as
    a rough diffuse surface of albedo 0.4, flat across the visible (Dierssen 2019's measured whitecaps), with no specular;
    and as the translucent heap of bubbles it is: most of a light's share (`kOceanFoamLevel`) reaches it through the mean
    surface, whichever way its facet faces (`OceanFoamLight`), so a wave's side away from the sun isn't dark.
- **Spray**: water thrown off the crests where they break, particles as stateless as the sea (the same time, the same
  spray).
  - *Slots.* Grids about the first view's eye (`SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT` levels of
    `SHADER_TYPES_OCEAN_SPRAY_CELLS` cells each way, each twice as coarse as the one inside it, the finest the surface's
    finest spacing, `OceanData::sprayCell`), faded across their outer quarters as the surface's rings are. A cell holds a
    slot at a place by hash. Its burst begins as a whitecap's front passes the place (`OceanSprayBurstAt`): from the
    texel just upwind and the one upwind of that in `gOceanBreaks`, the front's pace between their whitecaps' first steps
    carried on to the place, so a front sweeps a coarse texel's places one after another; a whitecap growing back upwind
    throws nothing, nor one that came up all at once but at its leading edge. It begins `kOceanSprayLead` early, so the
    spray is there first and the foam comes up under it, and lives `SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS` steps.
  - *Flight* (`OceanSprayVertex`), each sprite's in closed form from the burst's point of the surface now: thrown downwind
    at a share of its breaker's speed (the front's pace, within a range of the cascade's breaking waves' speed) and up as
    the wind tears it off, then gravity and linear drag toward the wind's drift. A burst is
    `SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES` sprites: a few wisps of mist the wind carries, faded where they go under the
    sea, and clumps of droplets from places of their own along the front, most rolling low over the crest. A clump hops:
    where it falls back onto the water (its
    height is over the sea under it, the longest cascades') it bounces a few times, each lower and turned, then skids on in
    the foam and dissolves, each at its own time.
  - *Light*, at the burst (`ComputeOceanSpray`): the air's light (through the clouds, the fog and the shadows) by the
    drops' phase, a forward lobe and a Lambertian sphere's for the light a dense clump scatters many times, plus the
    environment's mean; and the foam's light there (`OceanSprayBurst::settled`), which a clump takes most of in the air
    and all of once it has bounced, so it matches the foam it lands in; both through the aerial perspective.
  - *Drawn* (`OceanSprayVertex`, `FragmentSpray`): `ComputeOceanSpray` gathers each group's live bursts and
    `ComputeOceanSprayCount` scans the groups' counts into an indexed indirect draw. A burst no view can see is none
    (`OceanSprayInView`): the box that holds its sprites all their life (their fastest flights and hops at the least drag,
    the wind's drift, their largest size, the sea's height within `OceanData::seaHeight`, a bound of its spectra's) outside
    a plane of every view. A sprite faces the eye, drawn out
    along its velocity over a shutter's time, at least a fraction of a pixel across (a smaller one grown, fainter by the
    area). A clump's droplets are drawn in its fragments, a droplet a cell by hash (sized, stretched and turned apart),
    with a level of detail by the pixel: cells too small to see are merged into flecks, each wider and fainter than one
    droplet of its cell over the same area (`kOceanSprayFleckSpread`: as much water as the small droplets it stands for),
    and no coarser than two cells a clump's radius (`kOceanSprayFleckFewest`), past which the clump is its droplets' mean
    cover (else far off a clump were one droplet its size, and from above the spray was ovals); more of them toward the
    corners its hash picks, so no two clumps have one shape. A sprite whose middle and quad's corners are all behind what is drawn
    there is none (the vertex stage reads the main depth): behind a wave's crest were most of the draw's sprites. A
    fragment behind what is drawn, or between a clump's droplets, leaves first. A coarser level's burst draws
    fewer, larger clumps, laid flat along the water as the area they stand for looks from the eye. A wisp's quad ends as far
    as its shape can show (`kOceanSprayWispReach`), sparing the large wisps' empty pixels. The sprites go into a
    layer of their own by weighted blended transparency (the sum of light and coverage, the product of what passes:
    order independent, with no list to run out of), faded softly where they meet the depth behind; the composite lays it
    over the opaque surfaces, the clouds and the sun, under the transparent layers.
- **The reference** (`ComputeOceanReference`, the Ocean (reference) debug view): what the sea's light should come to,
  to fit the shading's against at the same pose. The sea path traced from the eye, a path a sea pixel a frame, each
  pixel's paths' mean and count kept in an image of its own (`gOceanReference`) while the camera, the sea's data and the
  lights stay as they are (`OceanData::referenceFrameCount`, which starts over when any of them changes: the sea's time
  stands still for it). A frame of more pixels than `kOceanReferencePathCount` traces one tile of each block of its tiles,
  in turn (Bayer's order; a tile is a thread group of the kernel, which so either traces or doesn't), so that a frame's
  time doesn't grow with its size: all of a large frame's paths would be seconds in one dispatch. A pixel shows the
  shading's light until its first path.
  A path starts on the surface as the pixel resolves it, with the shading's own normal and its lobe's alphas, and at
  every surface takes a facet of the lobe and is reflected or refracted by Fresnel's of seawater's index, from either
  side; a reflection is kept by Smith's height correlated masking of its two ways together. The lobes are Beckmann's,
  the shading's glitter's own functions (the facets are drawn by GGX's visible normals, whose tails are the longer, and
  counted by the two's ratio, `OceanReferenceFacetWeight`). The surfaces it meets after the first are found by stepping
  along its ray over the cascades' heights at the pixel's footprint (`OceanReferenceCross`: each step as long as the
  ray's clearance lets a sea of the steepest slope taken, several deviations of the mean sea's, then by false
  position), with a lobe there too of what the footprint averages away. The sun's light at a surface is taken where no
  wave is in its way from there, which is the sea's own shadow. Its limit: where a pixel's footprint is stretched,
  toward the horizon, the first surface's lobe holds the waves shorter than the footprint is long, and the rays from it
  cross heights as fine as the footprint is narrow, so the waves between the two hide the sun from the first surface
  twice, in the lobe's masking and in the ray's way; the far sea's glitter under a low sun is the darker for it.
  In the water a path carries one wavelength of the type's thirteen (`OceanData::waterOptics`, the frames taking them
  in turn) and its light that wavelength's share of red, green and blue (`waterRgb`), so the water's colors come of its
  spectra, not of a coefficient a channel. It flies on by the attenuation and is scattered by pure water's phase
  function or the particles', Fournier and Forand's, drawn from a table of its cumulative (`kOceanParticleCumulative`).
  The particles send over half of their light on within a few degrees of its way (`kOceanParticleCone`), where their
  phase function grows without bound: that light is taken as not scattered at all and the water as that much clearer
  (`OceanParticlePhaseSeen`, `OceanSeenOptics`), which halves the scatterings to walk and leaves the light seen from
  above as it was (the checks' Monte Carlo, with and without). A path's way on goes by the phase functions alone, so its
  weight never grows; and since such a path is rarely turned back up or along the sun's way, each scattering sends a
  branch there besides, the light along a way shared between the two by how densely each draws it (the path waits
  while its branch runs; a branch sends none of its own).
  The sun's light is taken at each scattering through the surface over it: a way up drawn from the lobe of the surface
  its light comes down by (found by one round of refraction from the mean plane), from the mean sea's lobe or over the
  whole sky, traced to the surface it does meet, whose own lobe says how much of the sun's light it sends down that way;
  and off or through the surfaces a path meets (the glitter, and a crest's thin water lit through its back), and onto
  the foam; each shadowed by the waves, the clouds and the fog. The sky's light is the environment's where a path
  leaves the sea, and at each scattering what its way on would carry out through the surface it meets.
  It leaves out the model, the bubbles under the foam, the spray, polarization, and a facet's light scattered again by
  the lobe it is of; a ray that runs out of steps shows magenta. Its pictures are measured with the upscaler and the
  glare off (`SPEEDO_UPSCALING=off`, `SPEEDO_LENS_GLARE=0`): the temporal upscaler holds a noisy pixel to its
  neighbors' range, which darkens the mean, and the bloom veils the sun's glitter over the rest of the sea. A
  wavelength's share of a color is under zero where the color is past sRGB's gamut, and so is the red of the bluer
  waters' light: a pixel shows none of a channel whose paths' mean is under zero, so while its paths are few the red of
  the water's light reads over its mean (measure the water's light in green).

## Under the surface

What the model holds under the sea's level (`Scene::Settings::oceanSeaLevel`, below) is lit by the light that comes
through the surface (`LightWater`, after the shadows, which go by the light's way in the air), where the scene stands on
the sea (`OceanData::present`; the sea's own pixels are lit as they are above it):

- **The waterline**: under is under the surface over the point, not under the mean level, so that the waterline on what stands in the sea moves with the waves and what goes by the depth follows the surface (`OceanDepthAt`): within the waves' reach of the mean level (`OceanData::seaHeight`), the undisplaced place whose point is over it found in two steps of the cascades that carry the surface's height (as a sprite's), its height all of theirs, faded out past half the reach so that there is no seam where the lookup stops. The main shading finds it once a pixel (`LightWaterAt`, `LightWaterDepth`; not for the sea's own pixels), and the passes that put the caustics back after it look it up again (`OceanSwingAt`); traced hits and the rest take the mean level.
- **The sky's light** (a directional light): in through the mean surface at its angle, Fresnel's share of it, bent by
  Snell's law and narrowed as much, so that a level surface under the water takes what went in; the shading takes the
  bent way as the light's.
- **A lamp's**: over the part of its straight way under the level, Fresnel's share where that crosses it.
- **Its reflectance**: a surface there reflects by its ior over the water's (`SurroundingIor`, `DielectricFresnel0`: the
  shading's and the traced hits', an iridescent film's outside too), so it loses its sheen: a dielectric's 4% head on
  becomes 0.3%. The indirect lighting's albedo keeps the air's.
- **The water by distance** (`OceanWaterLeft`): what is left of white light after a length along a beam, each of the
  type's wavelengths by its attenuation as a path sees it (`OceanSeenOptics`: the particles' forward cone stays in the
  beam), summed as the water's color weighs them. Not a coefficient a channel: water absorbs too unevenly within one
  (pure water three times as much at 700 nm as at 600), and red dimmed by one goes too fast.

The diffuse light under the water is tabulated per water type (`ocean::kDiffuseScattered`, `kDiffuseSeen` in `gfx/oceandiffuse.h`, made by `assettest --water-tables src/gfx/oceandiffuse.h` from the checks' Monte Carlo, `tools/watercarlo.h`, `tools/watertables.h`; the check holds them to a fresh run of the default water): per unit of the irradiance on the sea, of white light summed to rgb as the water's color is, from the sun overhead less its direct beam's first scattering (the shafts', made where the beam is) and from a sky alike in every direction, by depth (denser near the surface, down to ten of the type's longest lengths 1 / (absorption + backscattering)) and the eye's way. What a point scatters toward the eye is the water's cells'; the light along the eye's way (to the surface looking up, endless otherwise) is what a ray under the water that meets nothing sees. Each wavelength's light along the way is its scattered light's less its own water over the way, before the sum, so the colors with distance stay the spectra's. The particles' light within their forward cone goes on in the beam, as `OceanSeenOptics` has it. A photon's scattering adds its light to the depths either side of it (a tent), which takes each depth's light to its tent's mean; where the light falls the mean is taken back to the depth's own as an exponential's, which matters deep down, where the depths are far apart.

This is the mean. The sky's light varies about it by the waves' focusing, the Ocean Light volume's (`OceanLightAt`; for
the air's light alone, `OceanData::light`, a directional light over the horizon); the surface's own shadow and the
scene's along the bent way come with it (docs/ocean-plan.md, step 4). The sky's light and the rest come by the probes,
which see the water's environment under the water.

**The water's environment** (`OceanWaterEnvironment`, `ibl.slang`) is what a way under the sea sees where it meets nothing, in the sky's place: the backdrop from an eye under the waves (behind the near volume's water, below; Composite, without the air's shadows, fog and clouds over it), the probes' and the near field's rays (`EnvironmentRadianceSeenAt`), the traced rays and the reflections (`EnvironmentUnderWater`). The Ocean Environment pass makes it each frame the scene stands on the sea into an image, a slice of directions (around straight up and down from it) at each of the tables' depths (`ComputeOceanEnvironment`), which they look up (`OceanEnvironmentAt`: filtered within a slice, log-linear between two), rather than work it out where they look, which costs the main pass and the composite as much above the water as under it. It runs after the waves' images and keeps each view's eye's depth under the waves in its first row's alpha (`OceanEyeDepth`), by which the backdrop knows the eye is under. Every pass that reads the sky's views declares it beside them. Along the way, the tables' light (`OceanDiffuseSeen`: the image `SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE` holds every type's, the type's first row and its depth scale in `OceanData`), the sun's by the air's light's irradiance on the sea and Fresnel's share of it over the share overhead, the sky's by its irradiance; and the air's light's beam scattered once (`OceanBeamSeen`), in closed form per wavelength: along the way the beam falls by `exp(-c depth / bent)`, the eye's light by `exp(-c t)`. Looking up, what the mean surface sends down at the way's end, dimmed by the water over it: the sky in Snell's window, by Fresnel's from the water (averaged over the slopes' deviation either side, which softens the window's edge) and n squared (the window's solid angle is as much smaller), and what the surface reflects of the water's light mirrored, all of it past the critical angle. The depth is under the waves where the main pass shades the point; elsewhere (the passes without the waves' images) under the mean level, and a way up within the waves' reach of it sees the sky: the sea's own pixels and its reflections' rays start in its troughs. A surface under the water near the level reflects the sky there.

**The surface from below** (`ShadeSeaBelow`, `shading.slang`): the sea's back faces, seen from the water, as a dielectric's boundary from its denser side by Fresnel's own from seawater into the air at each facet of the sea's lobe (Beckmann's, stretched, as from above). What the lobe reflects of a uniform environment is the Environment BRDF table's fourth channel (`kEnvironmentBrdfSeaBelow`: the split sum's integral with that Fresnel, all of it past the critical angle; assettest holds it to its own integral), along the mirrored way the water's environment just under the surface. The rest goes through to the sky: the sky and its clouds through the fog toward them along the refracted way, times n squared (the window's solid angle is as much smaller), as wide as the lobe spreads it there (a facet's tilt turns the way through by n cos_i / cos_t - 1 of it, a reflection by 2: sharp straight up, wide at the window's edge). Where the visibility buffer traces reflections the glossy ray goes through the surface instead (`TracedGlossyRefraction`; its weight's alpha says so, `ReflectionThrough`, and the Reflection Trace pass starts it on the air's side, without the eye's water between), so what stands above shows in the window. A light above shines through the lobe by Walter et al.'s transmission (the facet `-(l + n v)`, its masking as from above), one under the water reflects off it. Foam lets no view through: it reflects the water's light from below (`kOceanFoamAlbedo`) and lets through the sky's and the lights' from above (`kOceanFoamThrough`: what it doesn't reflect, which it hardly absorbs).

**The water in the near volume.** From an eye under the waves (`OceanEyeDepth`) the view's near volume holds the water in the air's fog's place (`OceanWaterInVolume`, `fogvolume.slang`), the whole view until step 6 splits one the surface crosses. Whether the eye is under is the surface's as it is drawn over it (`OceanEyeDepthAt`, once a frame in the Ocean Environment pass): the undisplaced place whose point is over the eye found by every cascade's push across (`OceanDepthAt`'s two longest leave the shorter waves' push out, and the water's look stayed on until the eye was some centimetres over the surface drawn). The cells keep no history from the other medium (Fog Cull writes the frame's in the eye's slice, which Fog Scattering checks the last frame's against): the water's cells' light went on in the air's fog as the eye came up, fading over its history's frames. The renderer makes it for a view whose eye may be under (within the waves' highest reach of the level, the last frame's `OceanData::seaHeight`), as far as the diffuse tables reach (`ocean::DiffuseDepthScale`, at most `SHADER_TYPES_FOG_VOLUME_FAR`). The water's transmittance along the eye's way is the closed form by the length alone (`OceanWaterLeft`: the eye's way is all water, and a channel's coefficient goes wrong, above), so the volume holds only the light scattered toward the eye. Its cells (Fog Scattering, with their history), lit at their own place along their slice (not at the surface the pixel sees, as the fog's: a post's lower end lit the water behind it as a shallower place, a bright rim against the deep), take the diffuse light's (`OceanCellDiffuse`: the scattered table at the cell's depth under the mean level, by the eye's way, under the Ocean Light volume's mean there, so the water under a deck is darker) and the punctual lights' (`FogLightsAt`'s water: each light's way through the water as the surfaces under it take it, `LightWater`, scattered by the water's phase functions); the emitters' not yet. The shafts are the air's light's beam (`OceanCellBeam`), made at each slice's middle where the cells are summed (Fog Integrate), each frame, without a history to smear them as the waves sweep them: in through the mean surface, the Ocean Light volume's focusing with its shadows, dimmed over its way down and scattered at the angle to the eye (`OceanScatteredAfter`; within the particles' forward cone as at its edge: the seen optics take that light as the beam's own, but an eye looking along the beam sees it as a glow around the light, and with none, a dark disc of the cone hid the sun). The sum takes the water's transmittance between a slice's bounds as exponential per channel (`OceanWaterSpan`). A surface past the reach takes the water's endless light from there (`OceanWaterLight`) for as much as the rest of its way holds (`OceanWaterAlong`, which `AerialPerspectiveAt` takes from such an eye in the air's place); the backdrop the near volume to its reach or to the mean surface, the nearer, then the water's environment there (`OceanBackdropFromEye`). Summed to the reach, the cells' light is the environment's (the scattered table along an endless way is the seen), so the backdrop and a far surface agree.

### The Ocean Light volume

The direct beam under the surface as a share of its mean: levels about the first view's eye (`ocean::SetLight`,
`SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT`), each a quarter as wide as the one around it (the outermost `ocean::kLightWidth`),
its texels as much finer, of horizontal slices from a texel under the sea level down to its bottom, closer together near
the surface (by the square of their index); every level's slices side by side in one image, a level's rows under the
one's inside it. The outermost goes down a texel past the seabed where there is one (below), else past the model's lowest point (or to `ocean::kLightDepth`), so that it holds the floor, its ripples and the planet's curve; one inside as deep as its width's
share of that, and no deeper than the one around it: a beam wanders across as far as it goes down, and its grid's margin
is a level's texels. A slice's texels are sheared along the light refracted at the mean surface: a point's place is where
that light down to it left the mean level, so a flat sea's beams stay in their column and the slices between are blended
along them. A level's corner is on its texels: the grid's points stay where they are on the sea as the eye moves, and the
pattern doesn't swim.

Its sizes are its quality's (`ocean::kLightQualities`, the Caustics Quality setting below): the levels a side, a slice's
texels each way, the slices a level (`OceanData::lightLevelCount`, `lightSize`, `lightSliceCount`; high's the most there
are, the `SHADER_TYPES_OCEAN_LIGHT_*` sizes), and whether rays through the scene end the beams. `OceanData::lightLevels`
keeps its entries at the most's places, so that the lookups, unrolled over the most levels, index it by constants; the
grids, the beams' instances, the image's tiles and the blurs are packed by the levels made (`OceanLightLevelEntry` maps
one to the other). The images and buffers are frame graph transients sized by it, remade as the sides' are (below).

Made each frame from the sea's state alone, without history, as the sea is:

- **Ocean Light Test** (`ComputeOceanLightTest`): whether the air lets a beam to speak of through to the sea about the
  eye: the light through the fog near the ground and the clouds (`LightFog`, `LightClouds`) at 16 points each way over
  the outermost level, at the sea level. Where none has 1% of it (an overcast sky, thick fog), what so little light lights
  under the water takes no pattern from the waves: the passes after have no work, by the indirect arguments it leaves
  (`gOceanLightArgs`: no thread groups for the grid and Blur X, no instances for the beams), and Blur Y writes the mean.
  The test is on the gpu, where the clouds' shadow is, so nothing waits on a readback. It also leaves how deep anything
  reads the volume this frame: what the under side lights can be no deeper than the scene's floor under the mean level
  and the waves' reach over it (`OceanData::lightReach`), unless a view's eye is under the waves (`OceanEyeDepthAt`, the
  near volume's own test), whose water is lit down every slice. A slice whose slice before it is deeper than that
  (`OceanLightSliceUnread`) has its beams' triangles culled at the vertex, no blur, and the mean: a model whose lowest
  point is at the sea level has no floor, so its slices go as deep as they can, and an eye in it drew them all.
- **Ocean Light Grid** (`ComputeOceanLightGrid`): a grid a level of the surface's points at its texels' spacing, a margin
  past the slices for the beams that land inside from outside, each displaced by the cascades at the mips whose texels
  are that spacing (the waves the grid can't hold averaged out, as the surface's levels do). At each, the light refracted
  by its normal, and its share: what goes in through the surface there (the cosine to the light past Fresnel's share)
  over the level area its part of the surface covers (the normal's height), over the mean's. Over the sea that is the
  mean: the slopes' mean is none. And what the scene lets through of the beam: over the water, the light's shadow views
  at the point (the cascades, so the pass runs after the atlas is drawn); in it, how far down its refracted way it goes
  before it meets the model, a ray through the scene's structures (`BvhTraceScene`, either path) where that way passes
  the model's bounds (`OceanData::lightCasterMin`, `lightCasterMax`) and the quality has the rays. The clouds' shadow is
  the lit point's own (`LightFalloff`): kilometres across, it hardly moves over the few metres a beam goes aside.
- **Ocean Light Draw** (`VertexOceanLight`, `FragmentOceanLight`): each grid cell's two triangles drawn into every slice
  of its level, an instance a level's slice, where their beams land, added. A fragment's light is the share times the
  level area of the surface it came from over the area it covers there, the texel's: the place's derivatives across the
  texel are the triangle's, its places and where they land both linear in it (Wallace's caustics). Where the beams
  converge they brighten, where they fold over each other they add: the bright lines. At most `kOceanLightFocusMost` times as
  bright: a triangle focused smaller than a texel gives its whole focus to the one texel whose middle it covers, a bright
  texel that comes and goes with the waves. Where a slice is above the surface
  (a trough's air, which the lookup takes for water, as it does all under the mean level) the beam is the mean. Each
  vertex's light is dimmed by the shadow over the water and ends at the first slice past where its way met the scene:
  the lookup blends the two slices about a point, so a surface the beams meet, lit at its depth, takes the slice past it
  lit too (else the floor shadows itself). The fragments keep to their slice's tile; drawn over the whole image in one
  draw, without layered targets or storage images. A vertex hands its fragments one flat word: its instance, its level's
  `lightLevels` entry and its tile's texels' exponent (a power of two), so that a fragment shifts where a division was and
  reads only its level's texel, whose area it divides by (a wider interpolant, or that division at the vertex, drew slower).
- **Ocean Light Blur X, Blur Y and Images** (`ComputeOceanLightBlurX`, `ComputeOceanLightBlurY`): each slice blurred
  within its tile, along x then y through buffers, and copied into the image `LightWater` reads. Two Gaussians a slice
  (`OceanData::lightBlurs`, from `ocean::SetLight`): the sharp part's by the light's disk at the slice's way down, its
  angles narrowed by the water's index (a disk's variance across: its radius squared over 4), and the halo's adding what
  the particles scatter within their forward cone (Fermi and Eyges: the cone's scattering by the angles' variance across,
  half their mean square, by the way cubed over 3, over the share it scattered). The sharp part keeps the light the cone
  left unscattered, the halo the rest, each by the wavelengths' luminance as far down. The cone's share and its angles'
  mean square are the particles' phase function's (`ocean::kParticleConeShare`, `kParticleConeAngleSquare`, held to its
  table by assettest); its light stays in the beam, so the blur moves the beam's light and keeps its mean.

`LightWater` reads each level that holds the point (`OceanLightAt`) at its sheared place, between the two slices about
its depth under the surface over it (the waterline, above: the slices are made under the mean level, but by the mean level the light under a crest stepped on a flat line), from the mean over the waves' time at the surface to the first slice over its first texel (the mean, not 1: it holds the scene's shadow of the beam), a level over the one around it. On a wall the lookup moves out along the geometry normal across the sea by a texel and a half of each level (`kOceanLightAwayTexels`): a texel's light is of all it covers, a pillar's inside too, which the light doesn't reach, and the wall's own texels darkened as the slices got deeper, a ring on a sunlit pillar under the surface; one texel for the filter's reach, half of one for the texel the wall crosses. A level fades over its outer texels
and, where the one around it goes deeper, over its last slices' span into it (where both end on the floor the finer holds it), whose reading is skipped where the one
inside holds the point wholly. Where the volume holds the point its light takes the place of the point's own shadow,
which goes by the light's way in the air, unbent: the shadows under the water are the beams', bent at the surface and
blurred as the caustics are, as the water's forward scattering blurs them. Past the outermost's last slice and outside
it, the point's own shadow; the callers don't make theirs where a level holds the point wholly (`LightWaterHeld`,
`OceanLightHeld`, `LightAttenuationWater`).

Its mirror (the Caustics Above setting, below: off by default) is the light the surface reflects up, the dancing light
under a pier's deck or on a hull: as many levels again after the under side's (`SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT`),
made by the same passes in the same image, their slices going up from a texel over the sea level to the model's top (or `ocean::kLightHeight`, a level inside as much less
as it is narrower), sheared along the light the mean surface reflects (`lightShear`'s zw), each about the point over the
eye's place at its height. The grid's points are the same surface's at its own corners: at each, the light reflected by
its normal, its share Fresnel's over the mean surface's (none where it reflects the light down into the water), and the
ray up its way ending its beam where it meets the scene. Its beams fan out: a reflection turns one by twice its facet's
tilt, a refraction by a quarter of it, and the more the lower the sun. Where one lands further than the grid's margin from
its own place, or from a neighbor's along the cells' edges, its light is spread too thin to hold a pattern, and the
vertex takes the mean at its own place: the patterns high up are the longer waves', which focus further, as they are, and
no cell's triangle is wider than the margin, which bounds what the draw fills. Its blur is the light's disk alone: the air
scatters nothing out of the beam. `LightMirror` takes
it for a point over the surface under it (the waterline) as a second light, looked up off a wall as `LightWater`'s is, the volume's light mirrored in the mean level, from under it: Fresnel's
share at the mean surface times the mirror's light; where no level holds the point, the mean, times the shadow over the
water where the mean way comes from (the scene between not known). The main shading and the traced hits add it; the sea's
surface and its foam don't take it, and it doesn't light the air's fog.

The volume's light changes every frame on what holds still, which a temporal upscaler's history can't follow: it lags, and trails what was focused where it no longer is (bright ghosts under a still view). So with temporal upscaling the caustics are kept apart from its history (`OceanBeamApart`, `SHADER_TYPES_UPSCALE_CAUSTICS`), in a way any upscaler's reconstruction can take. A level's light is a lerp over the light around it, affine in the outside's, so a point's is `OceanLightFocusing`'s (with an outside of 1) plus the outside's difference from 1 by the share no level holds; a light's attenuation is then a rest plus a part the volume's light scales (`LightWater`'s and `LightMirror`'s `unfocused`). What changes from frame to frame is that light's swing about its mean over the waves' time: the image keeps the mean beside the light (its second channel, kept from frame to frame), drawn toward the light in Blur Y (`OceanLightMeansAfter`; at least a small share a frame, `kOceanLightMeanLeast`, so that with the waves' time still the mean doesn't keep the first frames' light, made before the scene's shadows of it), each texel's from the last frame's at the place it covers (a level's corner snaps to its texels as it follows the eye: `OceanData::lightLevelsBefore`), the light itself where there was none. The light kept is the last frame's drawn toward this frame's over `kOceanLightFollowTime` too: the slices are few, and a focus at one slice's depth for a frame, interpolated over the depths to the next, lit a streak down a pillar for that frame alone. The main pass takes what that part gains by the swing out of its color and keeps per pixel the part itself and the geometry normal across the sea the lookup moved along (`gShadingBeam`, `gShadingFocused`, `gShadingAway`, `gOceanBeam`: `OceanBeamStore`); the composite carries that through the air and the blended layers to its share of the pixel's light; after the reconstruction the Upscale Caustics pass (`ComputeUpscaleCaustics`) puts the swing back at the output's size, times 1 plus the share times the swing, the volume's at the point the output pixel shows, by that pixel's depth, moved as the shading's was. The share is the one of the 2x2 render pixels about the output pixel whose composite is most like the reconstruction there, so that beside a silhouette the air behind doesn't take the share of the surface in front. The passes after take that image (`UpscaleFrameTexture`). What glass and the sea's surface show of the opaque scene has its caustics too: the Transmission pass puts them back into its copy (the beam by the swing at its point, what the shading took out), before the composite makes the beam a share. What the history holds is the light by the volume's mean, which holds still; the share, a ratio of lights on the same surface, is smooth where the light isn't. The mean, not 1, because the volume's light holds the scene's shadow of the beam: where the reconstruction shows what the frame's own samples don't (its share lost or another surface's), it is off by the swing alone, not by the sun against the shadow. Without upscaling, or in a debug view, the frame keeps its caustics.

### The seabed

Where the water has a depth (the Depth setting, below; `OceanWaves`' `windSpectrum.w`), sand at the sea level less it
(`SeabedPlaceVertex`). The scene draws it as it draws the sea, not as the ground plane's triangles, so it follows Depth and
Sea Level with no reload and keeps out of the model's bounds (which the indirect lighting's clipmap covers): two draws more
of its own records after the surface's (`SHADER_TYPES_DRAW_FLAG_SEABED`), the surface's clipmap laid flat and curved onto
the planet as the sea is, which stays where it is; its material the scene's, in the slot after the sea's
(`SHADER_TYPES_MATERIAL_OCEAN_SEABED`: wet sand, rough). It is lit as any surface under the water is (above): the Ocean
Light volume's slices end on it, so the caustics and the beams' shadows land there. Its ripples are the shading's
(`SeabedNormal`): crests across the way the swell goes (else the wind sea), `kSeabedRippleLength` apart, bent by a value
noise a few of them wide, tilting the normal by their slopes and fading out where a pixel's footprint is wider than half
their length. It casts no shadow, and no ray meets it yet.

## Settings

The Environment window's Ocean section, the `SPEEDO_OCEAN_*` variables and Copy Scene (`Scene::Settings::oceanSwellHeight`
and the rest, `ocean::Waves`; `Scene::Settings::oceanWater`). The wind is the Wind section's, shared with the clouds and the
fog's banks (`Scene::Settings::windSpeed` and `windDirection`, `SPEEDO_WIND`): one wind at every height for now.

- **Ocean** (`Scene::SetGround`, on by default, `SPEEDO_OCEAN=0` off) loads the installed model again on the ocean, or off it on what the
  Ground section's Ground plane says, the views kept; where the scene starts or stops reaching the horizon (from no
  ground), `Views::SetScene` gives the kept perspective views no far plane, or one past the bounds from where they are.
  With no model it switches the sea alone on (taking out the ground plane alone), the views framed over it the first
  time, or off. A model opened while it is on stands on it (`windowedapplication::WishedGround`).
- **Beaufort** (in the Wind section): the force of the wind's speed (`ocean::BeaufortOf`, WMO's bands). Picking one sets the wind to the force's
  mean (the Met Office's table) and the fetch to where that wind's sea has the table's probable wave height as its
  significant height (`ocean::BeaufortFetch`, bisected on the analytic JONSWAP's), or to the fully developed sea's fetch
  where it can't reach it (the lightest winds: the table's ripples there are more than a wind sea of that speed makes).
  The swell is left as it is: it comes from elsewhere.
- **Time**: the waves' time is the scene's (`Scene::GetOceanTime`). `Settings::oceanTime` asks for a time, which the next
  frame takes (`SPEEDO_OCEAN_TIME`, written by Copy Scene to the millisecond, and the section's Time, to scrub through the
  waves while the time stands still); NaN asks for none, so a pose without it leaves the time going.
- **Sea Level**: how high the sea stands over the model's water line, else where the ground plane would be (m, -1000 to
  1000; 0 there): what the model holds under it is under the water.
- **Depth**: the water's depth (m, 0 to 1000; 0, Deep: bottomless): the waves of a shallow sea (TMA's factor, the
  dispersion with depth), and the seabed at the sea level less it (above).
- **Chop**: the wind sea's short waves' energy as a multiple of JONSWAP's (0 to 8; 1 its own).
- **Foam**: the whitecaps' coverage as a multiple of Monahan's (0 none, 1 theirs).
- **Whitecap Scale**: the shortest wavelength that breaks (2 to 100 m): shorter, more and smaller whitecaps scattered over
  the sea; longer, fewer and larger ones on the longest waves' crests. The threshold keeps the coverage. A sea whose peak
  wavelength over seven is longer breaks at that.
- **Spray**: the share of the slots under whitecaps whose bursts live (0 none, 1 all), and above 1 their coverage that
  many times (to 4).
- **Water**: the water's type (`ocean::kWaterTypes`, Jerlov's), whose light the sea gives back (above). Their coastal 3C
  and 5C are left out: Solonenko and Mobley's red rows for them repeat their ultraviolet's, and the absorption there is
  lost.
- **Caustics Above**: the Ocean Light volume's mirror (above), off by default. Its sides (`OceanData::lightSideCount`) size the
  volume's images and buffers, a side's rows each, so a change remakes them before the next frame as the emitters' stride
  does (`Scene::NeedsResize`, `Renderer::SetOceanLightSideCount`): off, the passes go over the under side alone (the grid,
  the beams' render area, the blur and the copy), and the main pass's shading is specialized without the mirror's light
  (`SHADER_TYPES_LAYERS_OCEAN_MIRROR`), so nothing of it is paid for.
- **Caustics Quality**: the Ocean Light volume's sizes (`ocean::kLightQualities`, above), by default the rendering's
  quality's (`quality::LevelOf`: low through BVHs, high with ray queries). Low is one level of 128 texels each way and 8
  slices without the rays, medium two of 256 and 8 with them, high two of 256 and 16. The draw's time goes by the beams'
  texels, the levels' and the slices' count times the texels'; fewer slices take the least from what the eye sees, a level
  fewer or coarser texels its finest pattern. A change remakes the images and buffers as Caustics Above's does
  (`Renderer::SetOceanLightQuality`), and the grid's indices where its size changes.

## Checks

assettest's `ocean` check runs the kernels on the cpu:
- the inverse FFT against a direct DFT;
- the default wind's sea's and a swell's significant heights over the cascades against their spectra's;
- one wave's surface, made as the gpu makes it, against its closed form, a day apart;
- the Beaufort presets: each force's sea over the cascades against the table's probable height (or under it, fully
  developed), at a chop of 1, and each force's winds at its band's edges;
- the lobe's slope variance (the cascades' and the shorter waves') against Cox and Munk's mean square slope at the presets of
  5, 10 and 15 m/s, at a chop of 1, both ways together, along the wind and across it, each within a quarter, and the cpu's integral of the spectrum's against the cascades' (the default sea, a
  swell over shallow water) within 3%;
- the foam at the presets of forces 3, 5 and 7, and at force 5's with whitecaps from 3 m (the third cascade's band cut):
  each foam cascade's derivatives and their rates sampled as a Gaussian of the covariances its amplitudes of the waves
  longer than the scale make, the share of the sea's area (each place's by its Jacobian) under the threshold and how
  often a whitecap ends times the foam it leaves (the model's), against Monahan's coverage
  within 15%; and `core::Erfc` and `ErfcScaled` against erfc's values;
- the sea's specular's table (`kEnvironmentBrdfSea`): a mirror's row against Fresnel's closed form, and entries of three
  rows against the lobe's integral of it made there, within 1%;
- the water's light: a Monte Carlo of a deep sea under a flat surface, the sun overhead (pure water's phase function and
  Fournier and Forand's of Petzold's backscattering share for the particles, tabulated: it integrates to 1 with that share;
  Fresnel's surface both ways; local estimates toward each view, within 5 degrees of the particles' forward peak its mean
  over that cone, which keeps the estimate's variance finite), against the fitted reflectance where pure water's
  backscattering leads, where the particles' does and in the open ocean's (IB's) blue, within 4%; and, the sun 60 degrees from
  overhead, against the light by angle (`OceanWaterAngles`, the shader's own) in the clearest water's blue and in the
  default type's green, where the particles' scattering leads and the light scattered many times with it, seen straight
  down, toward the sun (also low over the water, where one color for every angle is half of it), away from it and
  across, within 7%;
- what the reference's paths scatter by: the shader's table of the particles' cumulative and its cone against the Monte
  Carlo's own table; the particles' phase function as a scattering sees it, how densely their angles are drawn and the
  angles drawn (`OceanParticlePhaseSeen`, `OceanParticleDrawn`, `OceanParticleCosine`) against that table past the cone,
  and pure water's drawn cosines (`OceanPureCosine`) against its cumulative's closed form; a water's optics as a
  scattering sees them (`OceanSeenOptics`): the absorption and pure water's scattering as they were, the particles'
  without the cone's share; and the Monte Carlo with the particles' light within the cone unscattered against itself
  with all of the phase function, where the particles' scattering leads (III at 550 nm), within 5%;
- the water's light under a sky alike in every direction: the shader's table (`OceanWaterSkyAt`) against the light by
  angle's mean over the sky by quadrature, at the table's cosines and halfway between, each part's error times the largest
  coefficient a water type gives it within 0.5% of the particles' part;
- the sea's lobe (`OceanLobeDistribution`, `OceanLobeSeen`, the shader's own): its facets' areas along the surface
  summing to 1, and those a direction sees showing it the surface's own area toward it (what Smith's share is made
  for), for a round, a stretched and a narrow lobe seen 60 to 85 degrees from the normal, within 0.1%;
- the water's light through a sea's waves (`OceanWaterLit`, the shader's own): with no lobe over a flat sea against
  the light by angle times the light's cosine; and its five slopes against a sum over both slopes of the lobe's facets,
  of lobes of a deviation of 0.1 and of 0.2, in the default water's green under a sun 10 degrees up, seen 12 degrees
  down toward it, beside it, across its way and away from it, within 3%;
- the cascades' tiles: their weights none under 0 and their squares summing to 1, and each weight's gradient against
  central differences, at places up to a hundred sizes out, on a triangle's edge and by a lattice point, for each cascade,
  within 0.5% of one over the size;
- world's sea on the cpu: its first cascade at 16 texels each way against the checked kernels' surface of its spectrum,
  within 1e-5 of its largest (the same functions, the platform's libm against core's math); its heights at 16 points
  after 2, 4 and 8 steps, the last within 1e-3 m; 64 and 128 texels' heights against 256's, and each one's times;
  and the 64's displacements' fingerprint, for comparing platforms;
- with `--ocean-dump <file>` alone, a client's `SPEEDO_OCEAN_DUMP`: world's sea of 256 texels at its time against the
  gpu's cascades' displacements, each within a tenth of its largest;
- the water's color: the default type's against its reflectance made linear sRGB with the CIE's tables at 1 nm (that the
  folded weights make a flat spectrum white is checked when compiling);
- the clipmap's levels about several eyes: each ring covers its grid around the level inside it, the inner level's edge lands
  whole on the ring's hole's edge's grid points, and those are the ring's own, unmoved.
