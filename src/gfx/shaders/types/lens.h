#pragma once

// a view's camera's lens (LensData): motion blur and depth of field, the glare's ghosts, sources and flare, and the bloom

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// a view's camera's lens (the camera popup > Lens, see gfx/lens.h: a prescription, from which the cpu derives this each
// frame for the aperture the camera exposes with): what the Lens pass (ComputeLens, lens.slang) makes of the view's part
// of the frame at the output's size, between the frame's reconstruction and the final pass. gLensData[frame][view], a
// view of the split screen each (SHADER_TYPES_SPLIT_VIEW_COUNT); the passes run where any view's lens wants them, and
// pass through the views whose lens doesn't (see PushConstants::lens)
SHADER_CONSTANT(SHADER_TYPES_LENS_VIGNETTING_COUNT, 32u);
// an anamorphic lens's streaks at most: its cylinders' surfaces' pairs (four surfaces, six pairs)
SHADER_CONSTANT(SHADER_TYPES_LENS_STREAK_COUNT, 6u);
SHADER_PUBLIC struct LensData
{
	// the vignetting over the field: the light a point gets as a share of the axis's, at SHADER_TYPES_LENS_VIGNETTING_COUNT
	// field angles from the axis to fieldAngle (the view's corner's), 4 a float4
	alignas(16) FLOAT4(vignetting[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	// the cat's eye at the same field angles (see lens::Appearance::catEye: the bokeh's clipping disk's distance from
	// the pupil's, in radii, pointing to the center)
	alignas(16) FLOAT4(catEye[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	// the bokeh's radial profile at SHADER_TYPES_LENS_VIGNETTING_COUNT radii from a circle's center to its edge, for a
	// point nearer than the focus and one farther (see lens::Appearance::bokehNear: the spherical aberration's bright
	// rim or soft edge), at the reference circle's radius (bokehReference, mm; larger circles tend to uniform)
	alignas(16) FLOAT4(bokehNear[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	alignas(16) FLOAT4(bokehFar[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	// an anamorphic lens's streaks (see lens::Streak, ComputeStarburst): per pair of its cylinders' surfaces, rgb the
	// reflectances' product, w the line's half length across the sensor (mm); streakCount of them
	alignas(16) FLOAT4(streaks[SHADER_TYPES_LENS_STREAK_COUNT]);
	alignas(4) FLOAT1(bokehReference);
	alignas(4) FLOAT1(fieldAngle); // radians
	alignas(4) FLOAT1(focalLength); // mm
	alignas(4) FLOAT1(halfDiagonal); // mm: the sensor's, what the view's corner is from its center
	// the lateral chromatic aberration: the red and the blue images' heights over the green's
	alignas(4) FLOAT1(redScale);
	alignas(4) FLOAT1(blueScale);
	// the distortion: the third order coefficient in the image's radius over the half diagonal (negative: barrel), and the
	// margin the frame is rendered wider by so that nothing the lens's image reads is outside it (1 - the coefficient where
	// negative, over the least of the color scales; see Views::SetLens)
	alignas(4) FLOAT1(distortion);
	alignas(4) FLOAT1(margin);
	alignas(4) FLOAT1(transmittance); // on the axis
	alignas(4) FLOAT1(squeeze); // anamorphic: the horizontal squeeze, 1 spherical
	alignas(4) UINT1(enabled); // 0: the pinhole, the Lens pass doesn't run
	alignas(4) UINT1(bladeCount); // the aperture's blades (its polygon: the ghosts' shape, the starburst's streaks)
	// the glare (see the Bloom, Flare Sources and Flare passes): the view's ghosts this frame (LensGhost: gLensGhosts[frame]
	// from the view times SHADER_TYPES_LENS_GHOST_COUNT), the share of the light the lens veils over the view (the
	// bloom's), the entrance pupil's radius at the aperture (mm), the stop's radius (mm, the blades' polygon's apothem),
	// the first surface's clear radius (mm) and the gains the
	// sources are worth drawing by (see ComputeFlareSources: the brightest ghost's irradiance over a source's, the
	// starburst's at a millimeter)
	alignas(4) UINT1(ghostCount);
	alignas(4) FLOAT1(glare);
	alignas(4) FLOAT1(pupilRadius);
	alignas(4) FLOAT1(stopRadius);
	alignas(4) FLOAT1(entranceRadius);
	alignas(4) FLOAT1(ghostGain);
	alignas(4) FLOAT1(starGain);
	alignas(4) UINT1(flares); // whether the sources' ghosts and starbursts are drawn (the camera popup > Lens Glare)
	// the depth of field (see the DOF passes, dof.slang): whether it is drawn (a real lens's), the distance focused at
	// (mm, along the view), the aperture's diameter (mm: the focal length over the f-number), and how far the red's and
	// the blue's focal lengths are from the green's (mm: the longitudinal chromatic aberration, their circles of
	// confusion that much of the aperture's diameter over the focal length apart)
	alignas(4) UINT1(dof);
	alignas(4) FLOAT1(focusDistance);
	alignas(4) FLOAT1(apertureDiameter);
	alignas(4) FLOAT1(focusShiftRed);
	alignas(4) FLOAT1(focusShiftBlue);
	// the motion blur (see motionblur.slang): whether it is drawn, and the shutter's share of the frame's time (how far
	// along a frame's motion the shutter was open); and the sensor's grain (see SharpenLens): whether it is drawn, the
	// relative noise of a white pixel at the ISO (shot noise: the square root of the photons a full well holds at ISO
	// 100 over the ISO's gain), and the frame the noise is drawn for
	alignas(4) UINT1(motionBlur);
	alignas(4) FLOAT1(shutterShare);
	alignas(4) UINT1(grain);
	alignas(4) FLOAT1(grainNoise);
	alignas(4) UINT1(grainFrame);
	// the aperture stop's radius wide open (mm): the barrel's round opening, which the blades' polygon (stopRadius its
	// apothem) is cut by. wide open the blades are retracted behind it, so the aperture is round (no straight edges: no
	// starburst, round bokeh and ghosts), and a little stopped down the polygon's corners are still cut off
	alignas(4) FLOAT1(openRadius);
	alignas(4) UINT1(streakCount);
	alignas(4) UINT1(padding2);
	alignas(4) UINT1(padding3);
	alignas(4) UINT1(padding4);
	alignas(4) UINT1(padding5);
};
// the motion blur's longest blur, in the output's pixels, and its tiles' size
SHADER_CONSTANT(SHADER_TYPES_MOTION_BLUR_MAX, 64.0);
SHADER_CONSTANT(SHADER_TYPES_MOTION_BLUR_TILE_SIZE, 16u);
// the depth of field's circle of confusion's radius at most, in the output's pixels, and its tiles' size (the gather's reach is
// the tile's and its neighbors' largest circle)
SHADER_CONSTANT(SHADER_TYPES_DOF_MAX_COC, 48.0);
SHADER_CONSTANT(SHADER_TYPES_DOF_TILE_SIZE, 16u);

// a ghost of the lens (see lens::Ghost): a pair of its surfaces reflecting a ray back and forward again, as an affine map
// of the entrance onto the sensor per channel (red, green, blue: a wavelength each), a ray entering at a height y with
// the source's angle t landing at a y + b t, and crossing the aperture stop's plane first at as y + bs t
SHADER_PUBLIC struct LensGhost
{
	alignas(16) FLOAT4(sensor[3]); // per channel: a, b, as, bs
	alignas(16) FLOAT4(reflectance); // rgb: the two surfaces' reflectances' product per channel; w unused
};
// a lens's ghosts at most: its glass-air surfaces' pairs, n (n - 1) / 2, so 16 such surfaces (64 held 12 at most, and the
// 35 mm f/1.4's 12 make 66: an assert, the user's, 2026-11-06; assettest's lens check holds every lens to it)
SHADER_CONSTANT(SHADER_TYPES_LENS_GHOST_COUNT, 120u);

// a source of glare the frame holds (see ComputeFlareSources: a bright compact blob, the sun's disk, a lamp's bulb, a
// glint), which the Flare pass draws the ghosts and the starburst's far field of (its near field is every pixel's, see
// ComputeStarburst): where it is on the sensor (mm from its view's center, across over an anamorphic lens's squeeze),
// its light at the lens (rgb: radiance times solid angle, the renderer's units), the view's exposure and viewport (the
// output's pixels), and its strength (w: fading in over the frames it is found again, out over those it isn't, see
// ComputeFlareTrack), and the view it is in (whose lens draws it). gLensSources holds the frames' lists by parity,
// SHADER_TYPES_LENS_SOURCE_COUNT each (the sources tracked from frame to frame, the brightest of every view whose lens
// has glare), then the frame's candidates, SHADER_TYPES_LENS_CANDIDATE_COUNT, counted in gLensSourceCount's first three
// words
SHADER_PUBLIC struct LensSource
{
	alignas(16) FLOAT4(position); // xy mm; z the exposure; w the strength, 0 to 1
	alignas(16) FLOAT4(flux); // rgb; w the radius of its disk on the sensor (mm, see ComputeFlareSize)
	alignas(16) FLOAT4(viewport);
	// the point of the world it is at (homogeneous: the depth under it, w 0 a direction where it is the sky), which
	// ComputeFlareTrack projects each frame to find it again wherever the camera has turned or moved
	alignas(16) FLOAT4(world);
	alignas(16) UINT1(view);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2);
};
SHADER_CONSTANT(SHADER_TYPES_LENS_SOURCE_COUNT, 16u);
SHADER_CONSTANT(SHADER_TYPES_LENS_CANDIDATE_COUNT, 64u);
SHADER_CONSTANT(SHADER_TYPES_LENS_SOURCE_CANDIDATES, 2u); // the count's word, and the candidates' first at twice the source count
SHADER_CONSTANT(SHADER_TYPES_LENS_SOURCE_BUFFER_COUNT,
	((2u * SHADER_TYPES_LENS_SOURCE_COUNT) + SHADER_TYPES_LENS_CANDIDATE_COUNT));
// the starburst's near field (see ComputeStarburst): every pixel's spikes gathered at half the output's size as far as
// this many half texels, in tiles of this many half texels each way (their brightest, which bounds the reach); the
// sources' sprites draw the far field, crossfaded over the reach's second half
SHADER_CONSTANT(SHADER_TYPES_STAR_REACH, 32u);
SHADER_CONSTANT(SHADER_TYPES_STAR_TILE_SIZE, 16u);

// the Flare layout's push constants (flare.slang): the frame index, the most ghosts of the views' lenses (an instance per
// source and ghost, then one per source for its starburst; a source's view's lens may have fewer) and the output's size
// in pixels
SHADER_PUBLIC struct FlareConstants
{
	alignas(4) UINT1(frame);
	alignas(4) UINT1(ghostCount);
	alignas(4) UINT1(width);
	alignas(4) UINT1(height);
};

// the bloom's chain's levels (SHADER_TYPES_BLOOM_TEXTURE), each a storage image of gBloomLevels
SHADER_CONSTANT(SHADER_TYPES_BLOOM_LEVEL_COUNT, 6u);
SHADER_CONSTANT(SHADER_TYPES_STREAK_SCAN_THREAD_COUNT, 256u); // a row's group's threads, each a run of the row

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
