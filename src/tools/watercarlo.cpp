#include "watercarlo.h"

#include <algorithm>
#include <cmath>

namespace watercarlo
{

double Fresnel(double cosine, double from, double to)
{
	double sine = from / to * std::sqrt(std::max(1.0 - (cosine * cosine), 0.0));
	if (sine >= 1.0)
		return 1.0;
	double cosineOut = std::sqrt(1.0 - (sine * sine));
	double s = ((from * cosine) - (to * cosineOut)) / ((from * cosine) + (to * cosineOut));
	double p = ((from * cosineOut) - (to * cosine)) / ((from * cosineOut) + (to * cosine));
	return 0.5 * ((s * s) + (p * p));
}

double WaterPhase(double cosine)
{
	return (1.0 + (kWaterAnisotropy * cosine * cosine)) / (4.0 * kPi * (1.0 + (kWaterAnisotropy / 3.0)));
}

double ParticlePhase(double angle)
{
	constexpr double kNu = (3.0 - kParticleSlope) / 2.0;
	constexpr double kDeltaScale = 4.0 / (3.0 * (kParticleIndex - 1.0) * (kParticleIndex - 1.0));
	auto at = [](double psi)
	{
		double halfSine = core::Sin(0.5 * psi);
		double sine2 = halfSine * halfSine;
		double delta = kDeltaScale * sine2;
		double deltaNu = core::Pow(delta, kNu);
		double first = ((kNu * (1.0 - delta)) - (1.0 - deltaNu) + (((delta * (1.0 - deltaNu)) - (kNu * (1.0 - delta))) / sine2)) /
					   (4.0 * kPi * (1.0 - delta) * (1.0 - delta) * deltaNu);
		double back = core::Pow(kDeltaScale, kNu);
		double cosine = core::Cos(psi);
		return first + ((1.0 - back) / (16.0 * kPi * (kDeltaScale - 1.0) * back) * ((3.0 * cosine * cosine) - 1.0));
	};
	double delta = kDeltaScale * core::Sin(0.5 * angle) * core::Sin(0.5 * angle);
	if (std::abs(1.0 - delta) > 1e-5)
		return at(angle);
	return 0.5 * (at(angle * (1.0 - 1e-4)) + at(angle * (1.0 + 1e-4)));
}

ParticleTable::ParticleTable()
	: angles(kTableCount + 1)
	, phases(kTableCount + 1)
	, cumulative(kTableCount + 1)
{
	for (size_t index = 1; index <= kTableCount; index++)
	{
		double t = static_cast<double>(index) / kTableCount;
		angles[index] = kPi * t * t * t;
		phases[index] = ParticlePhase(angles[index]);
		double previous = index == 1 ? 0.0 : 2.0 * kPi * phases[index - 1] * core::Sin(angles[index - 1]);
		cumulative[index] = cumulative[index - 1] + (0.5 * (previous + (2.0 * kPi * phases[index] * core::Sin(angles[index]))) * (angles[index] - angles[index - 1]));
	}
	phases[0] = phases[1];
	total = cumulative[kTableCount];
}

double ParticleTable::At(double angle) const
{
	double t = core::Cbrt(std::clamp(angle, 0.0, kPi) / kPi) * kTableCount;
	size_t index = std::min(static_cast<size_t>(t), kTableCount - 1);
	double share = t - static_cast<double>(index);
	return (phases[index] + ((phases[index + 1] - phases[index]) * share)) / total;
}

double ParticleTable::Sample(double uniform) const
{
	double target = uniform * total;
	size_t index = static_cast<size_t>(std::upper_bound(cumulative.begin(), cumulative.end(), target) - cumulative.begin());
	index = std::clamp<size_t>(index, 1, kTableCount);
	double width = cumulative[index] - cumulative[index - 1];
	double share = width > 0.0 ? (target - cumulative[index - 1]) / width : 0.0;
	return angles[index - 1] + ((angles[index] - angles[index - 1]) * share);
}

Medium MediumOf(const gfx::ocean::WaterOptics& optics, double coneShare)
{
	double scattering = optics.scattering - (coneShare * (optics.scattering - optics.pureScattering));
	double attenuation = optics.absorption + scattering;
	return {.attenuation = attenuation, .albedo = scattering / attenuation, .pureShare = optics.pureScattering / scattering, .coneShare = coneShare};
}

} // namespace watercarlo
