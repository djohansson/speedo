#pragma once

#include <glm/vec3.hpp>

// the sky's sun and moon on the cpu (docs/ocean-plan.md, step 10, 3c): where the time puts them, and the atmosphere's
// transmittance toward them (its medium: world/shaders/atmosphere.h, its constants air.h's). what the server and the client
// work out alike; gfx lights the scene by them (gfx/environment.h's SkySun and SkyMoon). directions are unit vectors in
// the panorama's space: +x east, +y up, -z north, where the cameras look by default
namespace world::sky
{

// toward the sun at a latitude (degrees, north positive), a day of the year (1 the 1st of January) and a time of day
// (hours of local solar time: 12 the sun highest): the declination by the day (Cooper's), the hour angle by the time (15
// degrees an hour from noon; no equation of time)
[[nodiscard]] glm::vec3 SunDirection(float latitudeDegrees, float dayOfYear, float timeOfDay);

// the aerosols the sky's air has for a visibility through it at the ground (km: its meteorological visibility, where a
// dark object against the horizon keeps 2% of its contrast, Koschmieder's 3.912 over the extinction at 550 nm, the green
// channel's), times Hillaire's: the extinction it means less the air's own, over the aerosols' (none where the air's
// own scattering alone sees as far)
[[nodiscard]] float SkyAerosols(float visibility);

// the atmosphere's transmittance toward a direction (a unit vector, +y up), from the eye's altitude
// (SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE) to the top of the atmosphere, as the gpu's transmittance table has it: 0 where
// the planet is in the way (the sun below the horizon). aerosols: see SkyAerosols
[[nodiscard]] glm::vec3 SunTransmittance(const glm::vec3& direction, float aerosols = 1.0F);

// the moon where the time puts it: toward it (in SunDirection's frame), its illuminance at the top of the atmosphere at
// its phase (full SHADER_TYPES_ATMOSPHERE_MOON_ILLUMINANCE, a quarter about a twelfth of it: Allen's magnitudes, 0.026 a
// degree of phase angle and 4e-9 its fourth power), and its elongation from the sun (radians: pi at full)
struct Moon
{
	glm::vec3 direction{0.0F, 1.0F, 0.0F};
	float illuminance = 0.0F;
	float elongation = 0.0F;
};

// the moon at a latitude on a day of a year at a time of day (as SunDirection): a low precision ephemeris (Schlyter's,
// Meeus's leading terms, within a degree or two: the moon's mean longitude, anomaly and node, the sun's, the obliquity),
// the hour angle by the local sidereal time, so that the moon is where it is relative to the sun
[[nodiscard]] Moon MoonAt(float latitudeDegrees, float dayOfYear, float timeOfDay, int year);

// the local sidereal time (radians) at a day of a year and a local solar time (the sun's hour angle plus its right
// ascension): the stars' frame (gfx's SkyStars)
[[nodiscard]] float LocalSiderealTime(float dayOfYear, float timeOfDay, int year);

} // namespace world::sky
