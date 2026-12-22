#pragma once

// the sky and the environment: the image based lighting (EnvironmentData), the sky's tables, the aerial perspective and
// the fog's volume (AerialPerspectiveData), the clouds' images and the environment's prefiltering. what the air holds
// (the atmosphere's, the fog's and the clouds' media) is world's: world/shaders/air.h

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// the levels of the clouds' shadow's map about the eye (see SHADER_TYPES_CLOUD_SHADOW_TEXTURE), each a slot
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT, 4u);

// the specular's environment table's texels each way (see SHADER_TYPES_ENVIRONMENT_BRDF_TEXTURE)
SHADER_CONSTANT(SHADER_TYPES_ENVIRONMENT_BRDF_SIZE, 32u);

// (the atmosphere's constants, SHADER_TYPES_ATMOSPHERE_*, are world's: world/shaders/air.h)
// the stars: the celestial sphere's octahedral grid of cells, a side, each with a star or none (see SkyStars)
SHADER_CONSTANT(SHADER_TYPES_SKY_STAR_CELL_COUNT, 1024u);
// the sky's tables: the transmittance to the top of the atmosphere (by altitude and angle), the light scattered more than
// once (by altitude and the sun's angle), and the sky's view of itself (SHADER_TYPES_SKY_VIEW_TEXTURE)
SHADER_CONSTANT(SHADER_TYPES_SKY_TRANSMITTANCE_WIDTH, 256u);
SHADER_CONSTANT(SHADER_TYPES_SKY_TRANSMITTANCE_HEIGHT, 64u);
SHADER_CONSTANT(SHADER_TYPES_SKY_MULTIPLE_SCATTERING_SIDE, 32u);
SHADER_CONSTANT(SHADER_TYPES_SKY_VIEW_WIDTH, 256u);
SHADER_CONSTANT(SHADER_TYPES_SKY_VIEW_HEIGHT, 128u);
// the aerial perspective's volume (see AerialPerspectiveData), per view: _WIDTH by _HEIGHT cells across its viewport, and
// _SLICE_COUNT slices of distance along each cell's ray, the first at the eye, the second _NEAR meters from it and each after
// a constant factor farther, the last _FAR meters (the light shafts are near the eye, the haze kilometres off), each marched
// in _STEP_COUNT steps, their offsets turned every frame and the slices' light kept over frames (the first
// _HISTORY_SLICE_COUNT slices, to 2 km: the scene's reach, where the shadows and the probes are), as far as the planet's
// surface where the ray meets it (the backdrop takes the fog near the ground in closed form, see FogToSky)
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, 160u);
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT, 90u);
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT, 64u);
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT, 40u);
// and the air's light alone (gAerialPerspective[2], see AerialPerspectiveAirAt), in a coarser volume: a cell for every
// _AIR_SCALE of the volume's each way and along the rays, the cell's whose index is that many times its own
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE, 2u);
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_STEP_COUNT, 2u);
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_NEAR, 1.0);
SHADER_CONSTANT(SHADER_TYPES_AERIAL_PERSPECTIVE_FAR, 200000.0);
// the fog's near volume (see ComputeFogScattering, AerialPerspectiveData::fogReach), per view: _WIDTH by _HEIGHT cells
// across its viewport and _SLICE_COUNT slices along each cell's ray to the view's reach (fogReach, at most _FAR meters), the
// first at the eye, the others nearly evenly _KNEE meters apart near the eye and growing in proportion to the distance past
// it (as the cells across do), each cell lit at a point of it every frame and kept over frames; the aerial perspective's
// volume holds the fog past the reach. the images' size, and the most a quality takes of them
// (AerialPerspectiveData::fogVolumeSize, gfx::environment::kFogQualities)
SHADER_CONSTANT(SHADER_TYPES_FOG_VOLUME_WIDTH, 240u);
SHADER_CONSTANT(SHADER_TYPES_FOG_VOLUME_HEIGHT, 135u);
SHADER_CONSTANT(SHADER_TYPES_FOG_VOLUME_SLICE_COUNT, 128u);
SHADER_CONSTANT(SHADER_TYPES_FOG_VOLUME_KNEE, 2.0);
SHADER_CONSTANT(SHADER_TYPES_FOG_VOLUME_FAR, 300.0);
// its cells are lit in blocks of _BLOCK_SIDE across and a slice deep, which share the emitters' candidates (see
// ComputeFogScattering)
SHADER_CONSTANT(SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE, 8u);

// the clouds (docs/volumetrics-plan.md, step 7; see clouds.slang, AerialPerspectiveData::clouds; their images' and tiles'
// sizes are world's: world/shaders/air.h): their rays a frame, one per _DOWNSCALE by _DOWNSCALE pixels, through one of
// them turned every frame, which their image at the frame's size takes (the pixel whose turn it is) and keeps over frames
SHADER_CONSTANT(SHADER_TYPES_CLOUD_DOWNSCALE, 4u);
// the clouds' shadow's map (SHADER_TYPES_CLOUD_SHADOW_TEXTURE): a level's texels each way, how many times as far across
// each level is as the one before (the finest 2.2 km of 2 m texels, the last the weather's tile of 59 m ones), and the
// texels each way of the blocks a texel of which is made a frame (all of it over _TURN squared frames: the clouds drift
// a coarse texel in seconds)
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHADOW_SIZE, 1024u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE, 3.0);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHADOW_TURN, 8u);
// the clouds in the environment (SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE): its texels each way, the texels each way of
// the blocks a texel of which is made a frame, and its level the irradiance is summed over (of _IRRADIANCE_SIZE texels
// each way)
SHADER_CONSTANT(SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE, 512u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_ENVIRONMENT_TURN, 4u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_IRRADIANCE_LEVEL, 5u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_IRRADIANCE_SIZE, 16u);
// the fog's change to the environment's irradiance (SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE's rows after the clouds'): its
// levels, evenly spaced in the fog's optical depth straight up from them, the ground's the first and the last above it all
// (which changes nothing, so isn't kept), and the texels each way of the octahedral map of the sphere a level is summed
// over (each 2 by 2 directions)
SHADER_CONSTANT(SHADER_TYPES_FOG_IRRADIANCE_LEVEL_COUNT, 8u);
SHADER_CONSTANT(SHADER_TYPES_FOG_IRRADIANCE_SIZE, 16u);
// the clouds' volume (gCloudVolume): a level's texels each way across the ground, its bands through the layer, its
// levels (stacked along z, the finest first), how many times as far across each level is as the one before, and the
// finest's texels (km: 8 km of them, the last level 128 km)
SHADER_CONSTANT(SHADER_TYPES_CLOUD_VOLUME_SIZE, 128u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_VOLUME_BAND_COUNT, 32u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT, 5u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_VOLUME_LEVEL_SCALE, 2.0);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_VOLUME_TEXEL, 0.0625);

// the environment the scene is lit by (image based lighting, see gfx/environment.h): gEnvironment[0]
SHADER_PUBLIC struct EnvironmentData
{
	// the irradiance divided by pi, as spherical harmonics (bands 0 to 2, rgb): what a white Lambertian surface reflects;
	// w: the same of the prefiltered panorama's alpha (the luminance of the sun's light on surfaces, see EnvironmentSky)
	alignas(16) FLOAT4_ARRAY(irradiance, 9);
	// the prefiltered panorama (equirectangular, +y up, +x at its center and +z three quarters across, as Blender and the
	// glTF research set have it): mip i for roughness i / (levelCount - 1)
	alignas(4) UINT1(textureId);
	alignas(4) UINT1(samplerId);
	alignas(4) FLOAT1(levelCount);
	// the same for KHR_materials_sheen's Charlie lobe, in SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE (sampled with samplerId)
	alignas(4) FLOAT1(sheenLevelCount);
	// the sky (see atmosphere.h), which the shader evaluates where it is seen sharply (the backdrop, mirror reflections)
	// from its view of itself (SHADER_TYPES_SKY_VIEW_TEXTURE) rather than sampling the panorama's few texels, and which
	// the filter draws the panorama from. skySun: xyz towards the sun (in the panorama's space), w the cosine of its
	// radius; skySunRadiance: rgb its disk's radiance through the atmosphere, w 1 if the environment is the sky (else 0,
	// and none of these are used)
	alignas(16) FLOAT4(skySun);
	alignas(16) FLOAT4(skySunRadiance);
	// x: how much of the aerosols the sky's air has (see SkyMediumAt), times Hillaire's (a very clear day: see
	// gfx::environment::SkyAerosols, by the visibility through it)
	alignas(16) FLOAT4(skyAtmosphere);
	// the moon (see environment::MoonAt, SkyMoon): xyz toward it (in the panorama's space), w the cosine of its radius;
	// skyMoonRadiance: rgb its disk's mean radiance through the atmosphere at its phase over the share of a lit sphere's
	// light the phase shows (see SkyMoonDisk), w its illuminance at the top of the atmosphere at its phase (the renderer's
	// units: its sky is drawn by it, EnvironmentSkyView; 0 where there is no moon, a test's); skyNight: x the local
	// sidereal time and y the latitude (radians: the stars' frame, see SkyStars), z the night sky's radiance (airglow and
	// starlight, uniform), w unused
	alignas(16) FLOAT4(skyMoon);
	alignas(16) FLOAT4(skyMoonRadiance);
	alignas(16) FLOAT4(skyNight);
	// the sea under the sky, where the model stands on the ocean (docs/ocean-plan.md): below the horizon the sky's
	// environment is the sea's, the sky mirrored by the rough sea's mean reflectance there and the water's light (see
	// SkySeaRadiance): rgb the water's color (linear: ocean::WaterColor, by its type; 0 where there is no sea, the planet's
	// ground), w its slopes' variance along a direction (half the whole, see ocean::SlopeVariance)
	alignas(16) FLOAT4(skySea);
};

// the aerial perspective (see aerialperspective.slang, Hillaire 2020's): the light the sky's atmosphere scatters toward the
// eye between it and what it sees, and what it lets through of that, per view a volume over its frustum
// (gAerialPerspective: the views' stacked along z, see SHADER_TYPES_AERIAL_PERSPECTIVE_*), made each frame by
// ComputeAerialPerspective and applied by ComputeMain to everything drawn. gAerialPerspectiveData[frame][0]
SHADER_PUBLIC struct AerialPerspectiveData
{
	// xyz: toward the sky's sun, in the world (EnvironmentData::skySun turned back by the environment's rotation); w: its
	// illuminance at the top of the atmosphere (SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE times the environment's intensity)
	alignas(16) FLOAT4(sun);
	// the scene's unit in meters (SPEEDO_METERS_PER_UNIT), and the height of the planet's surface in the scene (its lowest
	// point: an eye there is SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE up, the sky's)
	alignas(4) FLOAT1(metersPerUnit);
	alignas(4) FLOAT1(groundHeight);
	// whether ComputeMain applies it (the environment is the sky, and it is on), the light of gLights whose shadow views
	// cast its light shafts (the sky's sun, if it has views), else SHADER_TYPES_NO_SHADOW, and the main views
	alignas(4) UINT1(enabled);
	alignas(4) UINT1(shaftLight);
	alignas(4) UINT1(viewCount);
	// how much of the light around the fog it scatters toward the eye comes from behind it (see FogAround,
	// environment::FogForwardShare)
	alignas(4) FLOAT1(fogForwardShare);
	// whether the volume holds the sky's air (its Aerial Perspective, where the physical sky lights the scene) or the fog
	// alone, and whether the physical sky lights the scene: its sun's or moon's light through the atmosphere (the
	// transmittance table, sun's w), else a directional light's in its colour (airColor), unattenuated above the fog
	alignas(4) UINT1(skyAir);
	alignas(4) UINT1(skyLighting);
	// per view: as far along it as the scene goes (as the shadows' cascades reach, see shadows::Plan), past which neither
	// the light shafts' shadow views nor the indirect lighting's probes hold anything
	alignas(16) FLOAT4(sceneDepths);
	// the fog near the ground, as world's FogMedium (world/shaders/air.h) has it, which FogMediumOf makes of this one's fog,
	// fogBanks and fogBankPlace. it scatters what it takes by its colour, by a phase of its own (fogScattering). the air's
	// light and the lights' (LightFog) go through both its layers; the sky's tables don't (they are far thinner than their
	// rows)
	alignas(16) FLOAT4(fog);
	// and what it scatters (xyz: of what it takes, per channel, its colour; w: its phase's asymmetry, Cornette-Shanks' g),
	// apart from fog, which the indirect lighting compares to know when to light its voxels again: neither changes what the
	// lights' light comes through (LightFog)
	alignas(16) FLOAT4(fogScattering);
	// the air's light's colour times its illuminance where the physical sky doesn't light the scene (rgb; the sun's w is 1
	// then), white where it does (the sun's or the moon's light through the atmosphere); w unused
	alignas(16) FLOAT4(airColor);
	// the history over frames (gAerialPerspectiveHistory, see ComputeAerialPerspective): the frames counted (the steps'
	// offsets turn by it), whether the last frame's is valid (the pass ran then), which of the two the frame writes (it
	// reads the other), and how much of the history a slice keeps (0.9: a tenth the frame's own samples)
	alignas(4) UINT1(frame);
	alignas(4) UINT1(history);
	alignas(4) UINT1(historySlot);
	alignas(4) FLOAT1(historyBlend);
	// the sky's views from the eyes (SHADER_TYPES_SKY_EYE_VIEW_TEXTURE, see ComputeSkyEyeView): whether they are made (the
	// sky is the environment: SkyRadiance samples them), and which views' the frame makes again (a bit each: the eye's
	// altitude, the sun or the air changed)
	alignas(4) UINT1(skyEyeView);
	alignas(4) UINT1(skyEyeViewRedraw);
	// the light of gLights the air is lit by (the sky's sun's or moon's, or the strongest directional light's: what sun's
	// and airColor's light is), SHADER_TYPES_NO_SHADOW for none: the punctual lights' scattering in the fog leaves it out
	// (see ComputeAerialPerspective)
	alignas(4) UINT1(airLight);
	// the fog's near volume (gFogVolume, see ComputeFogScattering): whether it is made (the fog is on), whether the last
	// frame's cells are valid (the pass ran then: AerialPerspectiveData::historySlot says which it wrote), and how much of
	// them a cell keeps each frame
	alignas(4) UINT1(fogVolume);
	alignas(4) UINT1(fogHistory);
	alignas(4) FLOAT1(fogHistoryBlend);
	// the frames the clouds' path traced reference has accumulated in their image (SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE,
	// see ComputeCloudReference): those it has shown in a row with their settings as they are, 0 the first
	alignas(4) UINT1(cloudReferenceFrameCount);
	// whether the clouds' shadow shades the air's light in the air and the fog, their shafts (see CloudShaftAt): where they
	// shade it (cloudShadow's x) and Light Shafts are on; the scene's surfaces take it by cloudShadow's x alone
	alignas(4) UINT1(cloudShafts);
	// whether the fog's change to the environment's irradiance (ComputeFogIrradiance's rows) was made last frame, which the
	// lookups take (see FogIrradianceAt): the shading passes before it read the last frame's
	alignas(4) UINT1(fogIrradiance);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2);
	// per view, how far along its rays it goes (meters: the scene's reach, sceneDepths', at most
	// SHADER_TYPES_FOG_VOLUME_FAR; 0 where it isn't made), the aerial perspective's volume holding the fog past it, and the
	// last frame's (its cells' history is where they were then)
	alignas(16) FLOAT4(fogReach);
	alignas(16) FLOAT4(fogPreviousReach);
	// and its size (xyz: its cells across a view and its slices, the quality's, gfx::environment::FogQuality: the first of
	// the images' SHADER_TYPES_FOG_VOLUME_WIDTH by _HEIGHT by _SLICE_COUNT each way)
	alignas(16) UINT4(fogVolumeSize);
	// the fog's banks and where they are (FogMedium's; their floor the scene's, ModelDesc::floor): the near volume takes them
	// by a noise (FogBankExtinction), everything else at their mean (fog's z and w)
	alignas(16) FLOAT4(fogBanks);
	alignas(16) FLOAT4(fogBankPlace);
	// the clouds (see clouds.slang): the same fields as world's CloudMedium (air.h), which describes them; and how finely
	// they are marched (cloudQuality, see gfx::environment::CloudQuality): x a step's length as a share of the distance
	// from the eye, y the shortest (km), z the steps a ray takes at most, w how many are lit together
	alignas(16) FLOAT4(clouds);
	alignas(16) FLOAT4(cloudPlace);
	alignas(16) FLOAT4(cloudShape);
	alignas(16) FLOAT4(cloudDetail);
	alignas(16) FLOAT4(cloudQuality);
	// the clouds' shadow (SHADER_TYPES_CLOUD_SHADOW_TEXTURE): x whether the lights take it (1), y whether the map is whole
	// (1: a share of it is made this frame; 0: all of it), z the texels either side of a level's seam that are made
	// besides (ComputeCloudShadowSeam; 0: none entered), w how far the wind takes the clouds a frame as the frames
	// usually go (km: a running mean, see CloudShadowFrames). its frame (cloudShadowPlace): xy where the wind has
	// taken the clouds (km along x and z, wrapped by SHADER_TYPES_CLOUD_WEATHER_TILE): the map's texels are the
	// clouds' places, the world's less this; zw how far the levels' middle went in that frame since the last (km).
	// and the levels' middle in that frame (cloudShadowMiddle's xy): the first view's eye's place in the map, where
	// the light's ray from it leaves the layer's base
	alignas(16) FLOAT4(cloudShadow);
	alignas(16) FLOAT4(cloudShadowPlace);
	alignas(16) FLOAT4(cloudShadowMiddle);
	// the map's levels whose turn is made this frame while it is whole, one a part of ComputeCloudShadow's dispatch (in
	// order along its x): the level in the low 8 bits, which of its turns it is above them (each level takes its own, see
	// CloudShadowTurn); ~0 past them
	alignas(16) UINT4(cloudShadowTurns);
	// how far the wind took the clouds this frame (xyz, km: cloudPlace's change), and w whether what keeps them over
	// frames follows it (1: a time lapse's drift, see ComputeCloudsResolve)
	alignas(16) FLOAT4(cloudMotion);
	// the clouds in the environment (SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE): x whether the environment's lookups take
	// them (1: there are clouds, and the map was made), y the texels each way of the blocks a texel of which is made
	// this frame (SHADER_TYPES_CLOUD_ENVIRONMENT_TURN, or fewer where the clouds drift fast; 1: every texel)
	alignas(16) FLOAT4(cloudEnvironment);
	// the clouds' volume (gCloudVolume, see ComputeCloudVolume): xy its levels' middle, the first view's eye's place in the
	// clouds' frame (km, the world's less cloudShadowPlace's xy); zw unused
	alignas(16) FLOAT4(cloudVolume);
};

// the environment's prefiltering kernels (the Environment layout, environment.slang): the roughness of the level written,
// and the source's mip count (its pyramid, down to 8 texels wide)
SHADER_PUBLIC struct EnvironmentFilterConstants
{
	alignas(4) FLOAT1(roughness);
	alignas(4) UINT1(sourceLevelCount);
	alignas(4) UINT1(light); // which light the sky's view is drawn for (EnvironmentSkyView): 0 the sun, 1 the moon
	alignas(4) UINT1(padding1);
};

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
