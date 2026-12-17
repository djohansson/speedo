#include "oceankernelsbridge.h"

#include <slang-cpp-prelude.h>

#include <algorithm>

// the kernels (oceankernels.generated.cpp): each runs its groups from varyingInput's start to its end
extern "C"
{
void OceanAmplitudes(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanTransformRows(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanSurfaceCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanClipmapCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanWaterCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanSkyCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanWaterLitCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanLobeCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanTilesCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void OceanScatterCheck(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
}

namespace oceankernels::bridge
{

namespace detail
{

using Float2 = Vector<float, 2>;
using Float4 = Vector<float, 4>;
using UInt4 = Vector<uint32_t, 4>;

// the kernels' global parameters: as oceankernels.slang declares them, in its order
struct Globals
{
	StructuredBuffer<OceanData> ocean;
	RWStructuredBuffer<float> amplitudes;
	RWStructuredBuffer<Float2> rows;
	StructuredBuffer<UInt4> sizes;
	RWStructuredBuffer<Float4> surface;
	StructuredBuffer<Float4> clipmapEye;
	RWStructuredBuffer<Float4> clipmap;
	RWStructuredBuffer<Float4> water;
};

Globals Make(const OceanData& ocean, UInt4& sizes)
{
	Globals globals{};
	globals.ocean.data = const_cast<OceanData*>(&ocean);
	globals.ocean.count = 1;
	globals.sizes.data = &sizes;
	globals.sizes.count = 1;
	return globals;
}

} // namespace detail

std::vector<float> Amplitudes(const OceanData& ocean, ForEach forEach)
{
	using namespace detail;

	constexpr uint32_t kGroupSize = 64;
	constexpr uint32_t kCount = SHADER_TYPES_OCEAN_CASCADE_COUNT * SHADER_TYPES_OCEAN_SIZE * SHADER_TYPES_OCEAN_SIZE;
	static_assert(kCount % kGroupSize == 0);
	std::vector<float> amplitudes(kCount);
	UInt4 sizes{0, 0, 0, 0};
	auto globals = Make(ocean, sizes);
	globals.amplitudes.data = amplitudes.data();
	globals.amplitudes.count = amplitudes.size();
	forEach(
		kCount / kGroupSize,
		[&](uint32_t group)
		{
			ComputeVaryingInput input{};
			input.startGroupID = {group, 0, 0};
			input.endGroupID = {group + 1, 1, 1};
			auto groupGlobals = globals;
			OceanAmplitudes(&input, nullptr, &groupGlobals);
		});
	return amplitudes;
}

void Transform(std::span<Complex> rows, uint32_t size)
{
	using namespace detail;

	OceanData ocean{};
	UInt4 sizes{size, 0, 0, 0};
	auto globals = Make(ocean, sizes);
	static_assert(sizeof(Complex) == sizeof(Float2));
	globals.rows.data = reinterpret_cast<Float2*>(rows.data());
	globals.rows.count = rows.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {static_cast<uint32_t>(rows.size() / size), 1, 1};
	OceanTransformRows(&input, nullptr, &globals);
}

std::vector<SurfaceTexel> Surface(const OceanData& ocean, std::span<const std::array<float, 4>> spectrum, uint32_t size)
{
	using namespace detail;

	size_t count = static_cast<size_t>(size) * size;
	std::vector<Float4> surface(count * 4, Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t texelIt = 0; texelIt < count; texelIt++)
		surface[texelIt] = Float4{spectrum[texelIt][0], spectrum[texelIt][1], spectrum[texelIt][2], spectrum[texelIt][3]};
	UInt4 sizes{0, size, 0, 0};
	auto globals = Make(ocean, sizes);
	globals.surface.data = surface.data();
	globals.surface.count = surface.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanSurfaceCheck(&input, nullptr, &globals);

	std::vector<SurfaceTexel> texels(count);
	for (size_t texelIt = 0; texelIt < count; texelIt++)
	{
		const auto& displacement = surface[count + (texelIt * 3)];
		const auto& slope = surface[count + (texelIt * 3) + 1];
		const auto& derivatives = surface[count + (texelIt * 3) + 2];
		texels[texelIt] = SurfaceTexel{
			.displacement = {displacement.x, displacement.y, displacement.z},
			.slope = {slope.x, slope.y},
			.derivatives = {derivatives.x, derivatives.y, derivatives.z},
			.jacobian = derivatives.w};
	}
	return texels;
}

ClipmapLevel Clipmap(std::array<float, 2> eye, float finestSpacing, uint32_t level)
{
	using namespace detail;

	constexpr uint32_t kSize = SHADER_TYPES_OCEAN_GRID_SIZE;
	constexpr uint32_t kQuadCount = kSize * kSize * 3 / 4;
	OceanData ocean{};
	UInt4 sizes{0, 0, level, 0};
	auto globals = Make(ocean, sizes);
	Float4 eyeData{eye[0], eye[1], finestSpacing, 0.0F};
	globals.clipmapEye.data = &eyeData;
	globals.clipmapEye.count = 1;
	std::vector<Float4> results(kQuadCount + (4 * kSize) + (2 * kSize), Float4{0.0F, 0.0F, 0.0F, 0.0F});
	globals.clipmap.data = results.data();
	globals.clipmap.count = results.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanClipmapCheck(&input, nullptr, &globals);

	ClipmapLevel result;
	for (uint32_t quadIt = 0; quadIt < kQuadCount; quadIt++)
		result.quads.push_back({static_cast<int32_t>(results[quadIt].x), static_cast<int32_t>(results[quadIt].y)});
	for (uint32_t pointIt = kQuadCount; pointIt < results.size(); pointIt++)
	{
		const auto& point = results[pointIt];
		(pointIt < kQuadCount + (4 * kSize) ? result.innerEdge : result.holeEdge).push_back({point.x, point.y, point.z});
	}
	return result;
}

std::vector<std::array<float, 3>> WaterAngles(const OceanData& ocean, std::span<const WaterRay> rays)
{
	using namespace detail;

	auto count = static_cast<uint32_t>(rays.size());
	UInt4 sizes{0, 0, 0, count};
	auto globals = Make(ocean, sizes);
	std::vector<Float4> water(3 * rays.size(), Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t rayIt = 0; rayIt < rays.size(); rayIt++)
	{
		const auto& ray = rays[rayIt];
		water[2 * rayIt] = Float4{ray.view[0], ray.view[1], ray.view[2], 0.0F};
		water[(2 * rayIt) + 1] = Float4{ray.toLight[0], ray.toLight[1], ray.toLight[2], 0.0F};
	}
	globals.water.data = water.data();
	globals.water.count = water.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanWaterCheck(&input, nullptr, &globals);

	std::vector<std::array<float, 3>> lights(rays.size());
	for (size_t rayIt = 0; rayIt < rays.size(); rayIt++)
	{
		const auto& light = water[(2 * rays.size()) + rayIt];
		lights[rayIt] = {light.x, light.y, light.z};
	}
	return lights;
}

std::vector<std::array<float, 2>> Lobes(std::span<const LobeCase> cases)
{
	using namespace detail;

	auto count = static_cast<uint32_t>(cases.size());
	UInt4 sizes{0, 0, 0, count};
	OceanData ocean{};
	auto globals = Make(ocean, sizes);
	std::vector<Float4> water(3 * cases.size(), Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
	{
		const auto& lobe = cases[caseIt];
		water[2 * caseIt] = Float4{lobe.facet[0], lobe.facet[1], lobe.facet[2], lobe.alphas[0]};
		water[(2 * caseIt) + 1] = Float4{lobe.direction[0], lobe.direction[1], lobe.direction[2], lobe.alphas[1]};
	}
	globals.water.data = water.data();
	globals.water.count = water.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanLobeCheck(&input, nullptr, &globals);

	std::vector<std::array<float, 2>> lobes(cases.size());
	for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
	{
		const auto& lobe = water[(2 * cases.size()) + caseIt];
		lobes[caseIt] = {lobe.x, lobe.y};
	}
	return lobes;
}

std::vector<std::array<float, 3>> WaterLit(const OceanData& ocean, std::span<const WaterLitRay> rays)
{
	using namespace detail;

	auto count = static_cast<uint32_t>(rays.size());
	UInt4 sizes{0, 0, 0, count};
	auto globals = Make(ocean, sizes);
	std::vector<Float4> water(5 * rays.size(), Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t rayIt = 0; rayIt < rays.size(); rayIt++)
	{
		const auto& ray = rays[rayIt];
		water[4 * rayIt] = Float4{ray.view[0], ray.view[1], ray.view[2], 0.0F};
		water[(4 * rayIt) + 1] = Float4{ray.toLight[0], ray.toLight[1], ray.toLight[2], ray.deviation};
		water[(4 * rayIt) + 2] = Float4{ray.seen[0], ray.seen[1], ray.seen[2], 0.0F};
		water[(4 * rayIt) + 3] = Float4{ray.into[0], ray.into[1], ray.into[2], 0.0F};
	}
	globals.water.data = water.data();
	globals.water.count = water.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanWaterLitCheck(&input, nullptr, &globals);

	std::vector<std::array<float, 3>> lights(rays.size());
	for (size_t rayIt = 0; rayIt < rays.size(); rayIt++)
	{
		const auto& light = water[(4 * rays.size()) + rayIt];
		lights[rayIt] = {light.x, light.y, light.z};
	}
	return lights;
}

std::vector<std::array<float, 3>> WaterSkies(std::span<const float> seenUps)
{
	using namespace detail;

	auto count = static_cast<uint32_t>(seenUps.size());
	UInt4 sizes{0, 0, 0, count};
	OceanData ocean{};
	auto globals = Make(ocean, sizes);
	std::vector<Float4> water(2 * seenUps.size(), Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t seenIt = 0; seenIt < seenUps.size(); seenIt++)
		water[seenIt] = Float4{seenUps[seenIt], 0.0F, 0.0F, 0.0F};
	globals.water.data = water.data();
	globals.water.count = water.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanSkyCheck(&input, nullptr, &globals);

	std::vector<std::array<float, 3>> parts(seenUps.size());
	for (size_t seenIt = 0; seenIt < seenUps.size(); seenIt++)
	{
		const auto& part = water[seenUps.size() + seenIt];
		parts[seenIt] = {part.x, part.y, part.z};
	}
	return parts;
}

std::vector<Tiles> TilesAt(std::span<const TilesCase> cases)
{
	using namespace detail;

	auto count = static_cast<uint32_t>(cases.size());
	UInt4 sizes{0, 0, 0, count};
	OceanData ocean{};
	auto globals = Make(ocean, sizes);
	std::vector<Float4> water(5 * cases.size(), Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
		water[caseIt] = Float4{cases[caseIt].place[0], cases[caseIt].place[1], cases[caseIt].size, static_cast<float>(cases[caseIt].cascade)};
	globals.water.data = water.data();
	globals.water.count = water.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanTilesCheck(&input, nullptr, &globals);

	std::vector<Tiles> tiles(cases.size());
	for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
	{
		const Float4* at = &water[cases.size() + (4 * caseIt)];
		auto corner = [](float x, float z) { return std::array<int32_t, 2>{static_cast<int32_t>(x), static_cast<int32_t>(z)}; };
		tiles[caseIt].corners = {corner(at[0].x, at[0].y), corner(at[0].z, at[0].w), corner(at[1].x, at[1].y)};
		tiles[caseIt].weights = {at[1].z, at[1].w, at[2].x};
		tiles[caseIt].gradients = {std::array<float, 2>{at[2].y, at[2].z}, std::array<float, 2>{at[2].w, at[3].x}, std::array<float, 2>{at[3].y, at[3].z}};
	}
	return tiles;
}

Scatter ScatterOf(std::span<const ScatterCase> cases, std::array<float, 3> optics)
{
	using namespace detail;

	auto count = static_cast<uint32_t>(cases.size());
	UInt4 sizes{kMostScatterNodeCount, 0, 0, count};
	OceanData ocean{};
	auto globals = Make(ocean, sizes);
	std::vector<Float4> water((2 * cases.size()) + 3 + kMostScatterNodeCount, Float4{0.0F, 0.0F, 0.0F, 0.0F});
	for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
		water[caseIt] = Float4{cases[caseIt].cosine, cases[caseIt].number, 0.0F, 0.0F};
	water[cases.size()] = Float4{optics[0], optics[1], optics[2], 0.0F};
	globals.water.data = water.data();
	globals.water.count = water.size();
	ComputeVaryingInput input{};
	input.startGroupID = {0, 0, 0};
	input.endGroupID = {1, 1, 1};
	OceanScatterCheck(&input, nullptr, &globals);

	Scatter result;
	result.cases.resize(cases.size());
	for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
	{
		const auto& values = water[cases.size() + 1 + caseIt];
		result.cases[caseIt] = {.phase = values.x, .drawn = values.y, .particleCosine = values.z, .pureCosine = values.w};
	}
	const auto& seen = water[(2 * cases.size()) + 1];
	result.optics = {seen.x, seen.y, seen.z};
	result.cone = seen.w;
	const auto& table = water[(2 * cases.size()) + 2];
	result.nodeCount = static_cast<uint32_t>(table.x);
	result.coneNode = static_cast<uint32_t>(table.y);
	result.coneShare = table.z;
	result.cumulative.resize(std::min(result.nodeCount, kMostScatterNodeCount));
	for (size_t nodeIt = 0; nodeIt < result.cumulative.size(); nodeIt++)
		result.cumulative[nodeIt] = water[(2 * cases.size()) + 3 + nodeIt].x;
	return result;
}

} // namespace oceankernels::bridge
