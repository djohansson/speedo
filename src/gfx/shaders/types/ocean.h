#pragma once

// the ocean as gfx draws it (OceanData): its images, whitecaps and foam, spray (OceanSprayBurst), light under the
// surface and clipmap. its waves are world's: world/shaders/sea.h

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>
// world's sea (its cascades' count): C++ includes it; slang has it from world's module (world/shaders.slang, which
// gfx/shaders/types.slang imports), so its types are declared once
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	include <world/shaders/sea.h>
#endif

// the ocean's waves' cascades (world/shaders/sea.h's, see ocean.slang, OceanData; docs/ocean-plan.md), each frame's
// resolved into SHADER_TYPES_OCEAN_IMAGE_COUNT images a cascade (its displacement and its divergence squared, its slopes,
// and its slopes' moments: see ComputeOceanColumns); and of the cascade whose band the whitecap scale cuts (see
// OceanData::whitecapWaveNumber, OceanWhitecapCut), its whitecaps' SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT more (its
// derivatives' fields of the waves longer than the scale) transformed past the cascades', resolved into an image
SHADER_CONSTANT(SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT, 2u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_IMAGE_COUNT, 3u);
// the whitecaps' foam (see ComputeOceanFoamColumns, OceanData::foamFirstStep): the waves longer than the whitecap scale break
// into it (OceanData::whitecapWaveNumber: the shorter's whitecaps are small and short, and scattered over the sea with no
// longer waves' crests gathering them, as a sea's do, they read as specks), of at most the first
// SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT cascades (the finest's, under a couple of meters, break without the air that whitens
// it), those that hold any (see OceanBreaks), and each texel of theirs keeps how many steps of the time (1/16 s each, the
// time's own) it has been since its surface was a whitecap, up to SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS (16 s: none left; see
// gOceanBreaks); a frame
// takes at most SHADER_TYPES_OCEAN_FOAM_STEP_COUNT steps, which catches up with a time that jumped over a few frames
SHADER_CONSTANT(SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT, 3u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS, 256u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_FOAM_STEP_COUNT, 8u);
// the wavelengths the water's optics are given at (see OceanData::waterOptics): every 25 nm from 400 nm, as its types' spectra
// are (ocean::kWaterSampleCount)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT, 13u);
// the diffuse light under the sea's tables (ocean::kDiffuseScattered, kDiffuseSeen; SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE):
// by its two sources, its depths and the eye's ways (ocean::kDiffuseSourceCount, kDiffuseDepthCount, kDiffuseDirectionCount)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_DIFFUSE_SOURCE_COUNT, 2u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT, 24u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_DIFFUSE_DIRECTION_COUNT, 13u);
// the water's environment's image (SHADER_TYPES_OCEAN_ENVIRONMENT_TEXTURE, see ComputeOceanEnvironment): its texels across
// the directions about a point (by their angle around straight up, from +x toward +z) and up and down them (by their angle
// from straight up), a slice of them a depth of the diffuse light's tables' (SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_ENVIRONMENT_WIDTH, 128u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_ENVIRONMENT_HEIGHT, 64u);
// the spray (see ComputeOceanSpray, docs/ocean-plan.md): drops thrown up where whitecaps break, particles in slots of grids
// about the first view's eye, SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT levels of SHADER_TYPES_OCEAN_SPRAY_CELLS cells each way,
// each twice as coarse as the one inside it, a slot a cell, its burst begun as a whitecap's front passes it and living
// SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS steps of the time (3 s); a whitecap that stops for at most
// SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS steps goes on as the same (see gOceanBreaks). ComputeOceanSpray gathers each group's live
// bursts (of SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE slots) at the start of its slots, and ComputeOceanSprayCount the groups'
// counts into where each group's bursts start among the drawn and the draw's instance count (a burst
// SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES sprites, wisps of mist and droplets, an instance
// SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES of them, six indices a sprite, see OceanSprayVertex: so that a vertex shader's
// wave holds many sprites' corners)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT, 5u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_CELLS, 256u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_SLOT_COUNT,
	(SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT * SHADER_TYPES_OCEAN_SPRAY_CELLS * SHADER_TYPES_OCEAN_SPRAY_CELLS));
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE, 256u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT,
	(SHADER_TYPES_OCEAN_SPRAY_SLOT_COUNT / SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE));
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS, 48u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS, 4u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES, 64u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES, 128u);
// gOceanSprayCounts: each group's live bursts, then where each group's start among the drawn; gOceanSprayDraw the draw's
// indexed indirect arguments (its index count, its instance count, its first index, its vertex offset, its first instance)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_STARTS, SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_COUNT_SIZE, (2u * SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT));
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SPRAY_DRAW_SIZE, 5u);
// the Ocean Light volume (see OceanData::light, docs/notes/ocean.md): the direct beam under the surface as a share of its
// mean: the waves' focusing, and what the scene lets through. levels about the eye (OceanData::lightLevelCount, at most
// SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT), each four times as far across as the one inside it (see ocean::kLightWidth), each
// of horizontal slices (lightSliceCount, at most SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT) of texels each way (lightSize, at
// most SHADER_TYPES_OCEAN_LIGHT_SIZE; its quality's, see ocean::kLightQualities), side by side in its image,
// SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT a row, a level's rows under the finer one's; drawn from a grid of the surface's points
// a level at its texels' spacing (see ComputeOceanLightGrid, VertexOceanLight), SHADER_TYPES_OCEAN_LIGHT_MARGIN of them past
// a slice's edges on each side (for the beams that land inside it from outside). and its mirror image over the water, of
// as many levels after them (SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT: the under side's, then the mirror's): the beam the
// surface reflects, as a share of its mean, each level's slices going up from a texel over the mean level (see
// ocean::kLightHeight, LightMirror)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT, 2u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT, 2u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_SIZE, 256u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT, 16u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_MARGIN, 16u);
// what its test (ComputeOceanLightTest) leaves for its passes in gOceanLightArgs, by the words they start at: the grid's
// and Blur X's thread groups (indirect dispatches' three words), the beams' draw (an indexed indirect draw's five), and
// whether the air lets enough of the light through to the sea about the eye for a beam to speak of (1, else 0: the
// passes have none of the work then, and Blur Y writes the mean), and how deep under the surface anything reads the
// volume this frame (a float's bits, m: see OceanLightSliceUnread)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_ARGS_GRID, 0u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_ARGS_BLUR, 3u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW, 6u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_ARGS_LIT, 11u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_ARGS_DEPTH, 12u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_LIGHT_ARGS_WORD_COUNT, 13u);
// the ocean's surface (docs/ocean-plan.md, step 2; see OceanPlaceVertex): a clipmap about each view's eye, levels of quads
// SHADER_TYPES_OCEAN_GRID_SIZE each way, each level twice as coarse as the one inside it, whose middle it leaves out; its two
// draws' vertex counts: the finest level whole, and each coarser level's ring (three quarters of its quads)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_GRID_SIZE, 128u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_CENTER_VERTEX_COUNT, (6u * SHADER_TYPES_OCEAN_GRID_SIZE * SHADER_TYPES_OCEAN_GRID_SIZE));
SHADER_CONSTANT(SHADER_TYPES_OCEAN_RING_VERTEX_COUNT,
	(6u * SHADER_TYPES_OCEAN_GRID_SIZE * SHADER_TYPES_OCEAN_GRID_SIZE * 3u / 4u));

// the ocean (docs/ocean-plan.md; see ocean.h, ocean.slang): its waves, the sum of SHADER_TYPES_OCEAN_CASCADE_COUNT cascades of a
// spectrum (gOceanSpectrum, made by ComputeOceanSpectrum where its settings change) brought to the frame's time and back from
// wave numbers to the sea each frame (ComputeOceanRows, ComputeOceanColumns), into the cascades' images
// (SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE and after). gOceanData[frame][0]
SHADER_PUBLIC struct OceanData
{
	// the waves: their spectrum, time and choppiness (see world/shaders/sea.h)
	alignas(16) SHADER_PUBLIC OceanWaves waves;
	// the surface (see OceanPlaceVertex): x the sea level (world space, the scene's units: where the ground plane would be), y the
	// planet's radius (m), which the sea is curved onto about the world's origin, z the slope variance of the waves shorter than
	// the finest cascade's (both ways together, see ocean::UnresolvedSlopeVariance), w how much more of it is along the wind
	// than across it, over the whole (their spread's); per view (to
	// SHADER_TYPES_SPLIT_VIEW_COUNT), its clipmap's finest spacing (m, by its eye's height over the sea); and the water's color
	// (linear, rgb: ocean::WaterColor, by its type, the light it gives back from under the surface as its base color), a how
	// far the light reaches in it (m; ocean::SetSurface): how wide a surface the light seen at a point came in through
	alignas(16) FLOAT4(surface);
	alignas(16) FLOAT4(finestSpacings);
	alignas(16) FLOAT4(water);
	// the water's light by the sun's and the eye's angles (see OceanWaterAngles), per channel as the water's color takes the
	// wavelengths (rgb; 0 where that is none): pure water's share of its light straight down with the sun overhead (the rest
	// the particles'), and the light scattered many times that a view across the light's way sees besides, over that light
	// (ocean::WaterLightOf); waterPure's a the diffuse light's tables' depth scale (m, ocean::DiffuseDepthScale: their
	// deepest depth, see OceanDiffuseSeen), waterMany's a unused
	alignas(16) FLOAT4(waterPure);
	alignas(16) FLOAT4(waterMany);
	// how far the waves' time went since the last frame (s; 0 where it stands still)
	alignas(4) FLOAT1(timeStep);
	// which of each cascade's two displacement images the frame writes (its parity: the other holds the last frame's), and
	// whether the other holds the last frame's (the passes ran then)
	alignas(4) UINT1(parity);
	alignas(4) UINT1(history);
	// the Jacobian under which the surface of a cascade that breaks into foam is a whitecap (its own of its waves longer than
	// the whitecap scale, see OceanWhitecaps), so that their foam covers the sea's share by its wind
	// (ocean::WhitecapThreshold)
	alignas(4) FLOAT1(whitecapThreshold);
	// the foam's steps the frame takes (see ComputeOceanFoamColumns): the first (a whole step of the time, as timeSteps) and
	// how many (at most SHADER_TYPES_OCEAN_FOAM_STEP_COUNT, 0: none), and whether the texels start from none (their steps
	// as yet unknown: the time jumped, or what makes the foam changed); and how long it has been since the last of them (s:
	// the foam's cover is at the frame's time, and the spray's age)
	alignas(4) UINT1(foamFirstStep);
	alignas(4) UINT1(foamStepCount);
	alignas(4) UINT1(foamReset);
	alignas(4) FLOAT1(foamAge);
	// the whitecap scale's wave number (rad/m: 2 pi over the shortest wavelength that breaks into foam, the Ocean section's
	// Whitecap Scale, see ocean::Waves::whitecapScale; on a band's end where it is within a hair of it, ocean::SetWaves): the
	// waves shorter don't
	alignas(4) FLOAT1(whitecapWaveNumber);
	// the whole sea's slopes' variance along a direction (half the whole: ocean::SlopeVariance, the spectrum's as the
	// cascades hold it and the shorter waves'): the sea's own shadow on its glitter, a light's share of a pixel's facets
	// by all the sea's waves and not its lobe's alone (BaseLobe)
	alignas(4) FLOAT1(slopeVariance);
	// 1 where the scene stands on the sea (else this is all none): what is under its level takes the light under the
	// surface (LightWater)
	alignas(4) UINT1(present);
	// the Ocean Light volume (see SHADER_TYPES_OCEAN_LIGHT_SIZE, LightWater): the gLights index of the directional light it
	// holds the beam of (SHADER_TYPES_NO_SHADOW: none made, the mean everywhere)
	alignas(4) UINT1(light);
	// per cascade that breaks into foam, how long its foam lasts (s: from 1 it fades by 1/e over it, to none 16 s on, see
	// OceanFoamCover): ocean::FoamLife's, ocean::kFoamPeriods of its waves' periods (2 pi over their frequencies' root mean
	// square), so that the larger whitecaps' foam lasts longer; the rest unused
	alignas(16) FLOAT4(foamLives);
	// the bubbles' (see OceanPixel::bubbles): rgb the water's color where they are densest (WaterColor's with their
	// backscattering, ocean::kBubbleBackscattering), a unused
	alignas(16) FLOAT4(bubbleWater);
	// per cascade that breaks into foam, how fast its breaking waves go (m/s: g over their frequencies' root mean square, the
	// phase speed of deep water's waves), which throws their spray (see ComputeOceanSpray); the rest unused
	alignas(16) FLOAT4(breakingSpeeds);
	// the spray (see ComputeOceanSpray): how much (the Ocean section's Spray, ocean::Waves::spray: 0 none), the finest
	// level's cells (m, by the eye's height), and the draw record it is drawn with (see SHADER_TYPES_DRAW_FLAG_SPRAY); and how
	// far the surface goes up or down from its level at most (m: ocean::kSeaHeightDeviations of its height's standard
	// deviation, the wind sea's and the swell's), which bounds where a burst's sprites go (see OceanSprayInView)
	alignas(4) FLOAT1(spray);
	alignas(4) FLOAT1(sprayCell);
	alignas(4) UINT1(sprayRecord);
	alignas(4) FLOAT1(seaHeight);
	// the variance of the horizontal displacement's divergence of the waves too short to break (shorter than the whitecap
	// scale, but the finest cascade's: the choppiness squared times their slopes', ocean::ShorterDivergence), which gather the
	// foam on their crests (see kOceanFoamCrests)
	alignas(4) FLOAT1(shorterDivergence);
	// the spray's look (the Ocean section's, ocean::Waves'): how high its bursts are thrown (a factor of kOceanSprayLift), and
	// its froth, the mounds of white water on the breakers (see kOceanSprayBillowSprites): how many (a factor of
	// kOceanSprayBillowDensity; 0 none) and how large (a factor of kOceanSprayBillowRadius); and how far from the first
	// view's eye it is drawn (m: fading out over the outer half of it, see OceanSprayVertex)
	alignas(4) FLOAT1(sprayHeight);
	alignas(4) FLOAT1(froth);
	alignas(4) FLOAT1(frothSize);
	alignas(4) FLOAT1(sprayDistance);
	// the foam the breakers leave behind, their wake's dense foam, its lace and its streaks (see OceanPixelAt, OceanLace): how
	// much of it (a factor of their shares of the surface, the wake's at most whole: 0 none, the whitecaps alone), how soft
	// the lace's and the streaks' threads are (a factor of kOceanLaceSoftness and kOceanStreakBlur: 0 distinct) and how much
	// they curl (a factor of their bends and of the streaks' meander: 0 straight)
	alignas(4) FLOAT1(foamTrails);
	alignas(4) FLOAT1(foamTrailBlur);
	alignas(4) FLOAT1(foamTrailCurl);
	// the breakers' lead (s; the Ocean section's, ocean::Waves'): the foam of each cascade that breaks, and the spray's
	// bursts, are drawn the way its breaking waves go in this time (breakingSpeeds) downwind of where its texels hold them
	// (see OceanPixelAt, OceanSprayBurstAt): on the front of the wave that broke, which has moved on since; under 0 behind
	alignas(4) FLOAT1(breakLead);
	// the least of the foam the breakers leave behind that is drawn out along the wind, whatever it blows (0 to 1; the Ocean
	// section's, ocean::Waves'): OceanFoamDrawn's floor, so that a light wind's sea has streaks where asked. 0: the wind's
	alignas(4) FLOAT1(foamTrailStreaks);
	// the frames the sea's path traced reference has accumulated in its image (SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE, see
	// ComputeOceanReference): those it has shown in a row with the sea as it is (its settings and its time), 0 the first
	alignas(4) UINT1(referenceFrameCount);
	// the Ocean Light volume's sides made, the rows its image holds (the Ocean section's Caustics Above:
	// SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT, its mirror too, see LightMirror; else 1, its under side alone)
	alignas(4) UINT1(lightSideCount);
	// and its quality's sizes (ocean::LightQuality, by the device; the images, buffers and passes are as large): its levels a
	// side, its slices' texels each way and its slices a level
	alignas(4) UINT1(lightLevelCount);
	alignas(4) UINT1(lightSize);
	alignas(4) UINT1(lightSliceCount);
	// the water type's first row in the diffuse light's tables' image (SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE)
	alignas(4) UINT1(diffuseRow);
	// a texel's place is sheared along the light refracted at the mean surface: a point's is where that light down to it
	// left the mean level (lightShear's xy how far across that light goes for a meter down); the mirror's along the light
	// the mean surface reflects, a point's where that light up to it left the mean level (zw, for a meter up)
	alignas(16) FLOAT4(lightShear);
	// each level (lightLevelCount a side), the finest first, the under side's and then the mirror's (see
	// SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT): its slices' corner (xy, m across the sea), its texels' spacing (z, m) and its
	// last slice's depth (w, m under the mean level; the mirror's height over it); its first slice a texel from the mean
	// level, the slices between closer together near the surface, by the square of their index
	alignas(16) FLOAT4_ARRAY(lightLevels, SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT * SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT);
	// and as the last frame made them, which its image's means over the waves' time were at (see OceanLightMeansAfter):
	// none (0) where it made none, or the image has been made again since
	alignas(16) FLOAT4_ARRAY(lightLevelsBefore, SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT * SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT);
	// each slice's blur, by level (lightSliceCount a level, see ComputeOceanLightBlurX, ocean::SetLight): the beam's two
	// parts' Gaussians' standard deviations (texels; x the sharp part's, y the halo's), and the sharp part's share of the
	// beam (z; w unused). the sharp
	// part is the light no particle scattered, spread by the light's disk alone; the halo the light the particles sent on
	// within their forward cone, which stays in the beam (OceanSeenOptics), spread by that too. the mirror's the sharp part
	// alone, through the air
	alignas(16) FLOAT4_ARRAY(lightBlurs, SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT * SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT * SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT);
	// where its beams' ways are traced through the scene's structures (see ComputeOceanLightGrid): the model's bounds
	// (xyz, world units), the rays traced at all (casterMin's w: 1, where the model has them; 0 none) and through what
	// moves too (casterMax's w: 1)
	alignas(16) FLOAT4(lightCasterMin);
	alignas(16) FLOAT4(lightCasterMax);
	// how deep under the surface what its under side lights can be where no view's eye is under the waves (x, m: the
	// scene's floor under the mean level and the waves' reach over it; yzw unused), past which no lookup goes then (see
	// ComputeOceanLightTest)
	alignas(16) FLOAT4(lightReach);
	// the water's optics at each of its type's wavelengths (see SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT, ocean::WaterOpticsAt),
	// for the reference's paths through it: x its attenuation (1/m: its absorption and its scattering), y its albedo (the
	// scattering's share of that), z pure water's share of the scattering (the rest the particles'), w unused; and the
	// wavelength's share of red, green and blue (rgb: a spectrum at those wavelengths made linear sRGB, a flat one white)
	alignas(16) FLOAT4_ARRAY(waterOptics, SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT);
	alignas(16) FLOAT4_ARRAY(waterRgb, SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT);
};

// a burst of the spray as ComputeOceanSpray leaves it for its draw (see OceanSprayVertex): the point of the surface it left,
// where that is now (world space), how long ago it began (s), its sprites' mean launch (m/s, along the world's axes) and its
// slot's cell (m: how densely the bursts lie), its drops' light toward the eye through the air (per its coverage), its
// coverage (a half float, the low bits) and its hash (the high: its sprites' own), and the light of the foam there, as seen
// through the air (a clump's as it falls into it, see kOceanSprayFoamLight)
SHADER_PUBLIC struct OceanSprayBurst
{
	alignas(16) FLOAT3(position);
	alignas(4) FLOAT1(age);
	alignas(16) FLOAT3(launch);
	alignas(4) FLOAT1(cell);
	alignas(16) FLOAT3(light);
	alignas(4) UINT1(coverageHash);
	alignas(16) FLOAT3(settled);
	alignas(4) UINT1(padding0);
};

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
