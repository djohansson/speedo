#include "watertables.h"

#include "watercarlo.h"

#include <gfx/ocean.h>

#include <core/math.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <format>

namespace watertables
{
namespace
{

using gfx::ocean::kDiffuseDepthCount;
using gfx::ocean::kDiffuseDirectionCount;
using gfx::ocean::kDiffuseSourceCount;
using gfx::ocean::kWaterSampleCount;

// a scattering's light toward each direction, by the angle of the way it went from straight down (kRingCount of them, evenly
// from 0 to pi): each phase function's mean over the ring of ways at that angle about the direction's (by kAzimuthCount
// azimuths), the particles' none within their cone and over what it leaves past it, as the photons scatter
constexpr size_t kRingCount = 2049;
constexpr size_t kAzimuthCount = 1024;
// the way's light: its integral by this many points evenly by the water's transmittance over it
constexpr size_t kAlongCount = 256;
// the tent's mean against the light's at its depth, by this many points a side
constexpr size_t kTentCount = 64;

struct Rings
{
	std::vector<double> pure;
	std::vector<double> particles;
};

Rings MakeRings(const watercarlo::ParticleTable& table, double coneAngle, ForEach forEach)
{
	Rings rings{.pure = std::vector<double>(kRingCount * kDiffuseDirectionCount), .particles = std::vector<double>(kRingCount * kDiffuseDirectionCount)};
	forEach(
		kRingCount,
		[&](uint32_t ringIt)
		{
			double ring = watercarlo::kPi * static_cast<double>(ringIt) / static_cast<double>(kRingCount - 1);
			for (size_t directionIt = 0; directionIt < kDiffuseDirectionCount; directionIt++)
			{
				// (the light's way toward the eye, from straight down: the eye's from straight up)
				double toward = watercarlo::kPi * static_cast<double>(directionIt) / static_cast<double>(kDiffuseDirectionCount - 1);
				double pure = 0.0;
				double particles = 0.0;
				for (size_t azimuthIt = 0; azimuthIt < kAzimuthCount; azimuthIt++)
				{
					double azimuth = watercarlo::kPi * (static_cast<double>(azimuthIt) + 0.5) / static_cast<double>(kAzimuthCount);
					double cosine = std::clamp((core::Cos(ring) * core::Cos(toward)) + (core::Sin(ring) * core::Sin(toward) * core::Cos(azimuth)), -1.0, 1.0);
					double angle = 2.0 * core::Asin(std::min(0.5 * std::sqrt(std::max(2.0 * (1.0 - cosine), 0.0)), 1.0));
					pure += watercarlo::WaterPhase(cosine);
					particles += angle < coneAngle ? 0.0 : table.At(angle) / (1.0 - gfx::ocean::kParticleConeShare);
				}
				rings.pure[(ringIt * kDiffuseDirectionCount) + directionIt] = pure / kAzimuthCount;
				rings.particles[(ringIt * kDiffuseDirectionCount) + directionIt] = particles / kAzimuthCount;
			}
		});
	return rings;
}

// the depths, and one past the deepest as far again as the last step, where its tent ends
std::array<double, kDiffuseDepthCount + 1> DepthsOf(double scale)
{
	std::array<double, kDiffuseDepthCount + 1> depths{};
	for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
		depths[depthIt] = gfx::ocean::DiffuseDepth(scale, depthIt);
	depths[kDiffuseDepthCount] = (2.0 * depths[kDiffuseDepthCount - 1]) - depths[kDiffuseDepthCount - 2];
	return depths;
}

// a tent's area (m): half the way between the depths on either side (the shallowest's from itself)
double TentArea(const std::array<double, kDiffuseDepthCount + 1>& depths, size_t depthIt)
{
	return 0.5 * (depths[depthIt + 1] - depths[depthIt == 0 ? 0 : depthIt - 1]);
}

// the tent's mean of an exponential of slope (1/m, falling with depth) over its value at the tent's depth
double TentBias(const std::array<double, kDiffuseDepthCount + 1>& depths, size_t depthIt, double slope)
{
	double sum = 0.0;
	double at = depths[depthIt];
	for (int side = 0; side < 2; side++)
	{
		if (side == 0 && depthIt == 0)
			continue;
		double from = side == 0 ? depths[depthIt - 1] : at;
		double to = side == 0 ? at : depths[depthIt + 1];
		double width = to - from;
		for (size_t pointIt = 0; pointIt < kTentCount; pointIt++)
		{
			double depth = from + (width * (static_cast<double>(pointIt) + 0.5) / kTentCount);
			double tent = side == 0 ? (depth - from) / width : (to - depth) / width;
			sum += tent * core::Exp(-slope * (depth - at)) * width / kTentCount;
		}
	}
	return sum / TentArea(depths, depthIt);
}

// a profile's value at a depth (m): between its depths as an exponential (as a line where either is none), past the deepest
// as its last step's exponential where it falls, else as the deepest's
double ProfileAt(const std::array<double, kDiffuseDepthCount + 1>& depths, std::span<const double> profile, double depth)
{
	size_t last = kDiffuseDepthCount - 1;
	if (depth >= depths[last])
	{
		if (profile[last] > 0.0 && profile[last - 1] > profile[last])
			return profile[last] * core::Exp(core::Log(profile[last] / profile[last - 1]) * (depth - depths[last]) / (depths[last] - depths[last - 1]));
		return profile[last];
	}
	size_t index = 0;
	while (index + 1 < last && depths[index + 1] <= depth)
		index++;
	double share = (depth - depths[index]) / (depths[index + 1] - depths[index]);
	double from = profile[index];
	double to = profile[index + 1];
	if (from > 0.0 && to > 0.0)
		return from * core::Exp(core::Log(to / from) * share);
	return from + ((to - from) * share);
}

} // namespace

Tables Make(size_t water, uint32_t chunkCount, size_t chunkPhotonCount, ForEach forEach)
{
	const watercarlo::ParticleTable table;
	double coneAngle = table.Sample(gfx::ocean::kParticleConeShare);
	auto rings = MakeRings(table, coneAngle, forEach);
	auto depths = DepthsOf(gfx::ocean::DiffuseDepthScale(water));
	constexpr size_t kProfileCount = kDiffuseDepthCount * kDiffuseDirectionCount;
	// (each wavelength's, source's and chunk's scattered light: depth by direction)
	size_t runCount = kWaterSampleCount * kDiffuseSourceCount * chunkCount;
	std::vector<double> scattered(runCount * kProfileCount);
	forEach(
		static_cast<uint32_t>(runCount),
		[&](uint32_t run)
		{
			size_t sample = run / (kDiffuseSourceCount * chunkCount);
			size_t source = (run / chunkCount) % kDiffuseSourceCount;
			uint32_t chunk = run % chunkCount;
			auto medium = watercarlo::MediumOf(gfx::ocean::WaterOpticsAt(water, sample), gfx::ocean::kParticleConeShare);
			watercarlo::Random random(chunk);
			std::span<double> sums(scattered.data() + (run * kProfileCount), kProfileCount);
			auto enter = [source](watercarlo::Random& numbers)
			{
				if (source == 0)
					return watercarlo::Entry{.direction = {0.0, 0.0, 1.0}, .weight = 1.0 - watercarlo::Fresnel(1.0, 1.0, watercarlo::kIndex)};
				// (a sky alike in every direction: the light's ways by their cosines, bent in)
				double cosine = std::sqrt(numbers());
				double azimuth = 2.0 * watercarlo::kPi * numbers();
				double sine = std::sqrt(std::max(1.0 - (cosine * cosine), 0.0)) / watercarlo::kIndex;
				return watercarlo::Entry{
					.direction = {sine * core::Cos(azimuth), sine * core::Sin(azimuth), std::sqrt(1.0 - (sine * sine))},
					.weight = 1.0 - watercarlo::Fresnel(cosine, 1.0, watercarlo::kIndex)};
			};
			auto score = [&](double depth, const glm::dvec3& direction, double weight, uint32_t scatterings)
			{
				// (the sun's direct beam's first scattering is the shafts')
				if (source == 0 && scatterings == 1)
					return;
				if (depth >= depths[kDiffuseDepthCount])
					return;
				size_t index = 0;
				while (index + 1 < kDiffuseDepthCount && depths[index + 1] <= depth)
					index++;
				double share = (depth - depths[index]) / (depths[index + 1] - depths[index]);
				double ring = core::Acos(std::clamp(direction.z, -1.0, 1.0)) / watercarlo::kPi * static_cast<double>(kRingCount - 1);
				size_t ringIt = std::min(static_cast<size_t>(ring), kRingCount - 2);
				double ringShare = ring - static_cast<double>(ringIt);
				for (size_t directionIt = 0; directionIt < kDiffuseDirectionCount; directionIt++)
				{
					auto at = [&](const std::vector<double>& phases)
					{
						double from = phases[(ringIt * kDiffuseDirectionCount) + directionIt];
						return from + ((phases[((ringIt + 1) * kDiffuseDirectionCount) + directionIt] - from) * ringShare);
					};
					double light = weight * ((medium.pureShare * at(rings.pure)) + ((1.0 - medium.pureShare) * at(rings.particles)));
					sums[(index * kDiffuseDirectionCount) + directionIt] += light * (1.0 - share);
					if (index + 1 < kDiffuseDepthCount)
						sums[((index + 1) * kDiffuseDirectionCount) + directionIt] += light * share;
				}
			};
			watercarlo::Walk(medium, table, random, chunkPhotonCount, enter, score);
			for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
				for (size_t directionIt = 0; directionIt < kDiffuseDirectionCount; directionIt++)
					sums[(depthIt * kDiffuseDirectionCount) + directionIt] /= static_cast<double>(chunkPhotonCount) * TentArea(depths, depthIt);
		});

	// each wavelength's and source's tents' means taken back to their depths' own, by the chunks' mean's slope there
	forEach(
		static_cast<uint32_t>(kWaterSampleCount * kDiffuseSourceCount),
		[&](uint32_t pair)
		{
			for (size_t directionIt = 0; directionIt < kDiffuseDirectionCount; directionIt++)
			{
				std::array<double, kDiffuseDepthCount> mean{};
				for (uint32_t chunk = 0; chunk < chunkCount; chunk++)
					for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
						mean[depthIt] += scattered[(((pair * chunkCount) + chunk) * kProfileCount) + (depthIt * kDiffuseDirectionCount) + directionIt] / chunkCount;
				for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
				{
					size_t above = depthIt == 0 ? 0 : depthIt - 1;
					size_t below = std::min(depthIt + 1, kDiffuseDepthCount - 1);
					if (!(mean[above] > 0.0 && mean[below] > 0.0))
						continue;
					// (where it falls: deep down, where the depths are far apart. near the surface, where the sun's light
					// scattered more than once rises from none, the depths are close and a rise's exponential wild)
					double slope = core::Log(mean[above] / mean[below]) / (depths[below] - depths[above]);
					if (!(slope > 0.0))
						continue;
					double bias = TentBias(depths, depthIt, slope);
					for (uint32_t chunk = 0; chunk < chunkCount; chunk++)
						scattered[(((pair * chunkCount) + chunk) * kProfileCount) + (depthIt * kDiffuseDirectionCount) + directionIt] /= bias;
				}
			}
		});

	// each wavelength's, source's and chunk's light along the eye's ways, from its scattered light
	std::vector<double> seen(runCount * kProfileCount);
	forEach(
		static_cast<uint32_t>(runCount),
		[&](uint32_t run)
		{
			size_t sample = run / (kDiffuseSourceCount * chunkCount);
			auto medium = watercarlo::MediumOf(gfx::ocean::WaterOpticsAt(water, sample), gfx::ocean::kParticleConeShare);
			for (size_t directionIt = 0; directionIt < kDiffuseDirectionCount; directionIt++)
			{
				std::array<double, kDiffuseDepthCount> profile{};
				for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
					profile[depthIt] = scattered[(run * kProfileCount) + (depthIt * kDiffuseDirectionCount) + directionIt];
				double up = gfx::ocean::DiffuseUp(directionIt);
				for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
				{
					// (up to the surface, or endlessly: the share of the way's transmittance it spans, by even steps of it)
					double length = up > 1e-9 ? depths[depthIt] / up : 0.0;
					double spanned = up > 1e-9 ? 1.0 - core::Exp(-medium.attenuation * length) : 1.0;
					double sum = 0.0;
					for (size_t alongIt = 0; alongIt < kAlongCount && spanned > 0.0; alongIt++)
					{
						double step = (static_cast<double>(alongIt) + 0.5) / kAlongCount;
						double along = -core::Log(1.0 - (step * spanned)) / medium.attenuation;
						sum += ProfileAt(depths, profile, std::max(depths[depthIt] - (up * along), 0.0));
					}
					seen[(run * kProfileCount) + (depthIt * kDiffuseDirectionCount) + directionIt] = sum / kAlongCount * spanned / medium.attenuation;
				}
			}
		});

	// summed to rgb a chunk, and their mean and its standard error
	Tables tables{
		.scattered = std::vector<double>(gfx::ocean::kDiffuseTableCount),
		.seen = std::vector<double>(gfx::ocean::kDiffuseTableCount),
		.scatteredError = std::vector<double>(gfx::ocean::kDiffuseTableCount),
		.seenError = std::vector<double>(gfx::ocean::kDiffuseTableCount),
	};
	for (size_t source = 0; source < kDiffuseSourceCount; source++)
		for (size_t depthIt = 0; depthIt < kDiffuseDepthCount; depthIt++)
			for (size_t directionIt = 0; directionIt < kDiffuseDirectionCount; directionIt++)
				for (int part = 0; part < 2; part++)
				{
					const auto& values = part == 0 ? scattered : seen;
					std::vector<std::array<double, 3>> chunks(chunkCount);
					for (size_t sample = 0; sample < kWaterSampleCount; sample++)
						for (uint32_t chunk = 0; chunk < chunkCount; chunk++)
						{
							size_t run = (((sample * kDiffuseSourceCount) + source) * chunkCount) + chunk;
							double value = values[(run * kProfileCount) + (depthIt * kDiffuseDirectionCount) + directionIt];
							for (size_t channelIt = 0; channelIt < 3; channelIt++)
								chunks[chunk][channelIt] += value * gfx::ocean::kSpectrumRgb[sample][channelIt];
						}
					size_t index = gfx::ocean::DiffuseIndex(source, depthIt, directionIt);
					for (size_t channelIt = 0; channelIt < 3; channelIt++)
					{
						double mean = 0.0;
						for (const auto& chunk : chunks)
							mean += chunk[channelIt] / chunkCount;
						double variance = 0.0;
						for (const auto& chunk : chunks)
							variance += (chunk[channelIt] - mean) * (chunk[channelIt] - mean) / (static_cast<double>(chunkCount) * (chunkCount - 1));
						(part == 0 ? tables.scattered : tables.seen)[index + channelIt] = std::max(mean, 0.0);
						(part == 0 ? tables.scatteredError : tables.seenError)[index + channelIt] = std::sqrt(variance);
					}
				}
	return tables;
}

std::string Header(std::span<const Tables> tables, std::string_view made)
{
	std::string text = std::format(
		"#pragma once\n\n"
		"// the diffuse light under the sea by water type (see ocean.h's kDiffuseSourceCount): made by assettest --water-tables\n"
		"// ({}), not by hand\n\n"
		"#include <gfx/ocean.h>\n\n"
		"#include <array>\n\n"
		"// clang-format off\n"
		"namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean\n{{\n\n",
		made);
	for (int part = 0; part < 2; part++)
	{
		text += std::format("constexpr std::array<std::array<float, kDiffuseTableCount>, kWaterTypes.size()> {}{{{{\n", part == 0 ? "kDiffuseScattered" : "kDiffuseSeen");
		for (const auto& type : tables)
		{
			const auto& values = part == 0 ? type.scattered : type.seen;
			text += "\t{";
			for (size_t valueIt = 0; valueIt < values.size(); valueIt++)
				text += std::format("{}{:#.5g}F,", valueIt % 12 == 0 ? "\n\t\t" : " ", values[valueIt]);
			text += "\n\t},\n";
		}
		text += "}};\n\n";
	}
	text += "} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean\n// clang-format on\n";
	return text;
}

} // namespace watertables
