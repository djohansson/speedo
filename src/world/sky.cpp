#include "sky.h"

#include <world/shaders/air.h>

#include <core/math.h>

#include <algorithm>
#include <cmath>
#include <numbers>

#include <glm/geometric.hpp>
#include <glm/gtc/constants.hpp>
#include <glm/trigonometric.hpp>

namespace world::sky
{

namespace
{

constexpr float kPi = std::numbers::pi_v<float>;

// days since J2000.0 (2000 January 1st, noon): the calendar's years to the year's first day (a leap day every fourth year;
// 2100's missing one is a day off past it), then the day and the time (local solar time standing in for universal time:
// the longitude's hour or so moves the moon half a degree)
[[nodiscard]] double DaysSinceJ2000(float dayOfYear, float timeOfDay, int year)
{
	auto floorDiv4 = [](int value) { return value >= 0 ? value / 4 : -((-value + 3) / 4); };
	double yearDays = (365.0 * (year - 2000)) + floorDiv4(year - 1) - 499;
	return yearDays + (static_cast<double>(dayOfYear) - 1.0) + (static_cast<double>(timeOfDay) / 24.0) - 0.5;
}

// the sun's ecliptic longitude (degrees) by the days since J2000.0: its mean longitude and the equation of the centre
[[nodiscard]] double SunLongitude(double days)
{
	double meanAnomaly = glm::radians(357.528 + (0.9856003 * days));
	return 280.460 + (0.9856474 * days) + (1.915 * core::Sin(meanAnomaly)) + (0.020 * core::Sin(2.0 * meanAnomaly));
}

[[nodiscard]] double Obliquity(double days)
{
	return glm::radians(23.439 - (0.0000004 * days));
}

// right ascension and declination (radians) of an ecliptic longitude and latitude (degrees)
void Equatorial(double longitude, double latitude, double obliquity, double& ascension, double& declination)
{
	double lambda = glm::radians(longitude);
	double beta = glm::radians(latitude);
	double x = core::Cos(beta) * core::Cos(lambda);
	double y = (core::Cos(obliquity) * core::Cos(beta) * core::Sin(lambda)) - (core::Sin(obliquity) * core::Sin(beta));
	double z = (core::Sin(obliquity) * core::Cos(beta) * core::Sin(lambda)) + (core::Cos(obliquity) * core::Sin(beta));
	ascension = core::Atan2(y, x);
	declination = core::Asin(std::clamp(z, -1.0, 1.0));
}

// toward a body at an hour angle and declination from a latitude (radians), as SunDirection's frame
[[nodiscard]] glm::vec3 TowardBody(double latitude, double hourAngle, double declination)
{
	double east = -core::Cos(declination) * core::Sin(hourAngle);
	double north = (core::Cos(latitude) * core::Sin(declination)) - (core::Sin(latitude) * core::Cos(declination) * core::Cos(hourAngle));
	double up = (core::Sin(latitude) * core::Sin(declination)) + (core::Cos(latitude) * core::Cos(declination) * core::Cos(hourAngle));
	return glm::normalize(glm::vec3(east, up, -north));
}

} // namespace

glm::vec3 SunDirection(float latitudeDegrees, float dayOfYear, float timeOfDay)
{
	float latitude = glm::radians(latitudeDegrees);
	float declination = glm::radians(-23.44F) * core::Cos(2.0F * kPi / 365.0F * (dayOfYear + 10.0F));
	float hourAngle = glm::radians(15.0F * (timeOfDay - 12.0F));
	float east = -core::Cos(declination) * core::Sin(hourAngle);
	float north = (core::Cos(latitude) * core::Sin(declination)) - (core::Sin(latitude) * core::Cos(declination) * core::Cos(hourAngle));
	float up = (core::Sin(latitude) * core::Sin(declination)) + (core::Cos(latitude) * core::Cos(declination) * core::Cos(hourAngle));
	return glm::normalize(glm::vec3(east, up, -north));
}

float SkyAerosols(float visibility)
{
	// the extinction at the ground (at 550 nm) the visibility means, less the air's own: the aerosols', in Hillaire's
	double extinction = 3.912 / std::max(static_cast<double>(visibility), 1e-3);
	return static_cast<float>(std::max(extinction - SHADER_TYPES_ATMOSPHERE_RAYLEIGH_G, 0.0) / SHADER_TYPES_ATMOSPHERE_MIE_EXTINCTION);
}

glm::vec3 SunTransmittance(const glm::vec3& direction, float aerosols)
{
	// in doubles, km from the planet's center (as world's atmosphere.h's SkyMediumAt and EnvironmentSkyTransmittance,
	// which integrate the same optical depth in floats)
	constexpr double kBottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	constexpr double kTop = SHADER_TYPES_ATMOSPHERE_TOP_RADIUS;
	glm::dvec3 origin(0.0, kBottom + SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE, 0.0);
	glm::dvec3 d = glm::normalize(glm::dvec3(direction));
	auto sphere = [&origin, &d](double radius)
	{
		double b = glm::dot(origin, d);
		double discriminant = (b * b) - (glm::dot(origin, origin) - (radius * radius));
		if (discriminant < 0.0)
			return -1.0;
		double root = std::sqrt(discriminant);
		return -b - root >= 0.0 ? -b - root : (-b + root >= 0.0 ? -b + root : -1.0);
	};
	if (sphere(kBottom) >= 0.0)
		return glm::vec3(0.0F);
	double end = sphere(kTop);
	constexpr int kStepCount = 256;
	double step = end / kStepCount;
	glm::dvec3 depth(0.0);
	for (int stepIt = 0; stepIt < kStepCount; stepIt++)
	{
		double altitude = glm::length(origin + (d * ((stepIt + 0.5) * step))) - kBottom;
		double rayleigh = core::Exp(-altitude / SHADER_TYPES_ATMOSPHERE_RAYLEIGH_SCALE_HEIGHT);
		double mie = core::Exp(-altitude / SHADER_TYPES_ATMOSPHERE_MIE_SCALE_HEIGHT) * aerosols;
		double ozone = std::max(0.0, 1.0 - (std::abs(altitude - SHADER_TYPES_ATMOSPHERE_OZONE_CENTER) / SHADER_TYPES_ATMOSPHERE_OZONE_HALF_WIDTH));
		depth += (glm::dvec3(SHADER_TYPES_ATMOSPHERE_RAYLEIGH_R, SHADER_TYPES_ATMOSPHERE_RAYLEIGH_G, SHADER_TYPES_ATMOSPHERE_RAYLEIGH_B) * rayleigh +
				  glm::dvec3(SHADER_TYPES_ATMOSPHERE_MIE_EXTINCTION * mie) +
				  glm::dvec3(SHADER_TYPES_ATMOSPHERE_OZONE_R, SHADER_TYPES_ATMOSPHERE_OZONE_G, SHADER_TYPES_ATMOSPHERE_OZONE_B) * ozone) *
				 step;
	}
	return glm::vec3(core::Exp(-depth.x), core::Exp(-depth.y), core::Exp(-depth.z));
}

float LocalSiderealTime(float dayOfYear, float timeOfDay, int year)
{
	double days = DaysSinceJ2000(dayOfYear, timeOfDay, year);
	double ascension = 0.0;
	double declination = 0.0;
	Equatorial(SunLongitude(days), 0.0, Obliquity(days), ascension, declination);
	double hourAngle = glm::radians(15.0 * (static_cast<double>(timeOfDay) - 12.0));
	return static_cast<float>(std::fmod((hourAngle + ascension) + (4.0 * glm::pi<double>()), 2.0 * glm::pi<double>()));
}

Moon MoonAt(float latitudeDegrees, float dayOfYear, float timeOfDay, int year)
{
	double days = DaysSinceJ2000(dayOfYear, timeOfDay, year);
	double meanLongitude = 218.316 + (13.176396 * days);
	double meanAnomaly = glm::radians(134.963 + (13.064993 * days));
	double node = glm::radians(93.272 + (13.229350 * days));
	double longitude = meanLongitude + (6.289 * core::Sin(meanAnomaly));
	double latitude = 5.128 * core::Sin(node);
	double ascension = 0.0;
	double declination = 0.0;
	Equatorial(longitude, latitude, Obliquity(days), ascension, declination);
	double hourAngle = static_cast<double>(LocalSiderealTime(dayOfYear, timeOfDay, year)) - ascension;
	Moon moon{.direction = TowardBody(glm::radians(static_cast<double>(latitudeDegrees)), hourAngle, declination)};
	auto sun = SunDirection(latitudeDegrees, dayOfYear, timeOfDay);
	moon.elongation = core::Acos(std::clamp(glm::dot(moon.direction, sun), -1.0F, 1.0F));
	// Allen's: by the phase angle (sun, moon, earth: 180 degrees less the elongation), 0 at full
	double phaseAngle = 180.0 - glm::degrees(static_cast<double>(moon.elongation));
	double magnitudes = (0.026 * phaseAngle) + (4e-9 * phaseAngle * phaseAngle * phaseAngle * phaseAngle);
	moon.illuminance = static_cast<float>(SHADER_TYPES_ATMOSPHERE_MOON_ILLUMINANCE * core::Pow(10.0, -0.4 * magnitudes));
	return moon;
}

} // namespace world::sky
