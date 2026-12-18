#pragma once

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// the air (docs/ocean-plan.md, step 10, 3c): what it holds at a point, the same to the gpu and the cpu, C and slang alike
// (gfx's types/sky.h includes it); its functions, slang alone, are atmosphere.h's, fog.h's and clouds.h's

// the sky's atmosphere, Earth's (Hillaire 2020, "A Scalable and Production Ready Sky and Atmosphere Rendering Technique",
// after Bruneton's: see atmosphere.h): in kilometres. the ground and the top of the atmosphere, from the planet's center,
// and the eye's height over the ground
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS, 6360.0);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_TOP_RADIUS, 6460.0);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE, 0.0005);
// air (Rayleigh): scattering per km at the ground, rgb, falling off by exp(-altitude / its scale height)
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_RAYLEIGH_R, 5.802e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_RAYLEIGH_G, 13.558e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_RAYLEIGH_B, 33.1e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_RAYLEIGH_SCALE_HEIGHT, 8.0);
// aerosols (Mie): scattering and extinction per km at the ground, grey, their scale height, and the phase's asymmetry
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_MIE_SCATTERING, 3.996e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_MIE_EXTINCTION, 4.440e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_MIE_SCALE_HEIGHT, 1.2);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_MIE_G, 0.8);
// the sun's illuminance at the top of the atmosphere, white, in the renderer's lux: its light at the ground at half past
// ten (59 degrees up, see gfx::environment::kSkyReferenceTimeOfDay) is the 2.2 the directional light of the sky before it
// gave (the real sun's is about 120000: the renderer's light is scaled down, the exposure with it)
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE, 2.6);
// a real lux in the renderer's units: the sun's 128000 at the top of the atmosphere is SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_LUX, (SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE / 128000.0));
// the moon: its illuminance at the top of the atmosphere when full (0.26 lux), falling with its phase (see
// environment::MoonAt), its disk the sun's size within a hundredth of a degree; and the night sky's radiance besides it,
// airglow and starlight, uniform (a dark rural sky's, a quarter of a millicandela a square metre)
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_MOON_ILLUMINANCE, (0.26 * SHADER_TYPES_ATMOSPHERE_LUX));
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_NIGHT_RADIANCE, (2.5e-4 * SHADER_TYPES_ATMOSPHERE_LUX));
// ozone: absorption per km at its densest, rgb, in a layer 30 km thick around 25 km up, densest in its middle
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_OZONE_R, 0.650e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_OZONE_G, 1.881e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_OZONE_B, 0.085e-3);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_OZONE_CENTER, 25.0);
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_OZONE_HALF_WIDTH, 15.0);
// the ground's albedo (the planet's, below the horizon: what the scene's own ground doesn't cover)
SHADER_CONSTANT(SHADER_TYPES_ATMOSPHERE_GROUND_ALBEDO, 0.3);

// the clouds' images (see clouds.h): their shape's noise, a tile of _SHAPE_SIZE texels each way (3d: simplex-Worley and
// Worley at three frequencies), their detail's (_DETAIL_SIZE, Worley at three frequencies), and their weather over the
// ground (_WEATHER_SIZE, 2d); and the tiles' sizes (km): the detail's, the weather's (the shape's is a setting:
// CloudMedium::cloudDetail's y)
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHAPE_SIZE, 128u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_DETAIL_SIZE, 64u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_WEATHER_SIZE, 1024u);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_DETAIL_TILE, 0.8);
SHADER_CONSTANT(SHADER_TYPES_CLOUD_WEATHER_TILE, 60.0);

#ifdef __cplusplus
extern "C"
{
#endif

// the fog near the ground (see fog.h), a layer of the air denser near the planet's surface (droplets and haze) on top of
// the atmosphere's, whose density falls exponentially with the height: fog's x its extinction at the surface (per km:
// 3.912 over its visibility, Koschmieder's), 0 for none; y its scale height (km); z and w its banks' mean as a second such
// layer (fogBanks' extinction times their coverage, and their scale height; 0 and 1 for none). its banks
// (docs/volumetrics-plan.md, step 6), low and dense, in banks and wisps: fogBanks' x their extinction within a bank at the
// ground (per km; 0 for none), y their scale height (km), z the share of the ground they cover, w their size across (m);
// and where they are: fogBankPlace's xyz where the wind has taken them (meters, the world's), w the altitude (km) of the
// floor they lie on (their scale height is above it). gfx's AerialPerspectiveData has the same fields
SHADER_PUBLIC struct FogMedium
{
	alignas(16) FLOAT4(fog);
	alignas(16) FLOAT4(fogBanks);
	alignas(16) FLOAT4(fogBankPlace);
};

// the clouds (see clouds.h; docs/volumetrics-plan.md, step 7): x how much of the sky they cover (0 for none), y the
// altitude of their base (km over the planet's surface), z their layer's thickness (km), w their extinction within a
// cloud (per km); cloudPlace: xz where the wind has taken them (km, the world's), y how far their billows have risen
// through them (km, see environment::kCloudRise: the noises' lookups take it with the drift, the weather's are by xz
// alone), w whether the last frame's image is valid (1; it has the clouds' history: gfx's alone); and their shape (see
// clouds.h's CloudShape): cloudShape x how far their formations are separate heaps rather than masses (0 to 1), y the
// heaps' size (km between them), z their height (km), w their outlines' irregularity (0 to 1); cloudDetail x how deep the
// billows cut a heap (the share of its height), y the billows' size (km: the shape's tile), z how much the finer noise
// erodes their edges (0 to 1), w their edges' softness (the density under which they fade). gfx's AerialPerspectiveData
// has the same fields
SHADER_PUBLIC struct CloudMedium
{
	alignas(16) FLOAT4(clouds);
	alignas(16) FLOAT4(cloudPlace);
	alignas(16) FLOAT4(cloudShape);
	alignas(16) FLOAT4(cloudDetail);
};

// the air between two points (see transmittance.h): sky's x the atmosphere's aerosols (times Hillaire's, see
// world::sky::SkyAerosols), y the scene's ground's height (meters, the world's y), at the sky's eye's altitude over the
// planet's surface (SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE; nothing lower), z and w none; and its fog and clouds
SHADER_PUBLIC struct AirMedium
{
	alignas(16) FLOAT4(sky);
	SHADER_PUBLIC FogMedium fog;
	SHADER_PUBLIC CloudMedium clouds;
};

// the gpu's air checked against the cpu's (SPEEDO_AIR_DUMP, assettest --air-dump): the medium a frame of the gpu's held,
// and per probe (see transmittance.h's AirProbe) its segment's ends (xyz, meters, the world's) and the transmittance the
// gpu found along it (rgb), three each
SHADER_CONSTANT(SHADER_TYPES_AIR_PROBE_COUNT, 8u);
SHADER_PUBLIC struct AirDump
{
	SHADER_PUBLIC AirMedium medium;
	alignas(16) FLOAT4_ARRAY(probes, SHADER_TYPES_AIR_PROBE_COUNT * 3u);
};

#ifdef __cplusplus
}
#endif

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
