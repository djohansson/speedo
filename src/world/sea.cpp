#include "sea.h"
#include "ocean.h"

#include <core/assert.h>
#include <core/taskexecutor.h>

#include <slang-cpp-prelude.h>

#include <bit>

// the kernels (sea.generated.cpp, from sea.slang): each runs its groups from varyingInput's start to its end
extern "C"
{
void SeaSpectrum(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void SeaRows(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void SeaColumns(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void SeaDisplacements(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void SeaHeights(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
}

namespace world::ocean
{

namespace
{

using Float2 = Vector<float, 2>;
using Float4 = Vector<float, 4>;
using UInt4 = Vector<uint32_t, 4>;
static_assert(sizeof(Float2) == sizeof(glm::vec2) && sizeof(Float4) == sizeof(glm::vec4));

// the kernels' global parameters: as sea.slang declares them, in its order
struct Globals
{
	StructuredBuffer<OceanWaves> waves;
	StructuredBuffer<UInt4> sizes;
	RWStructuredBuffer<Float4> spectrum;
	RWStructuredBuffer<Float2> fields;
	RWStructuredBuffer<Float4> displacements;
	RWStructuredBuffer<Float4> queries;
};

template <typename T, typename U>
void Bind(T& buffer, std::span<U> values)
{
	buffer.data = reinterpret_cast<decltype(buffer.data)>(const_cast<std::remove_const_t<U>*>(values.data())); //NOLINT(cppcoreguidelines-pro-type-reinterpret-cast, cppcoreguidelines-pro-type-const-cast)
	buffer.count = values.size();
}

// a kernel's groups, on the executor (each group its own copy of the globals, which the kernel may write to)
void Dispatch(void (*kernel)(ComputeVaryingInput*, void*, void*), uint32_t groupCount, const Globals& globals, core::TaskExecutor& executor)
{
	executor.ForEach(
		groupCount,
		[kernel, &globals](size_t group)
		{
			ComputeVaryingInput input{};
			input.startGroupID = {static_cast<uint32_t>(group), 0, 0};
			input.endGroupID = {static_cast<uint32_t>(group) + 1, 1, 1};
			auto groupGlobals = globals;
			kernel(&input, nullptr, &groupGlobals);
		});
}

} // namespace

Sea::Sea(const OceanWaves& waves, uint32_t texelCount, core::TaskExecutor& executor)
	: myWaves(waves)
	, myTexelCount(texelCount)
	, mySpectrum(static_cast<size_t>(SHADER_TYPES_OCEAN_CASCADE_COUNT) * texelCount * texelCount)
	, myFields(static_cast<size_t>(SHADER_TYPES_OCEAN_CASCADE_COUNT) * SHADER_TYPES_OCEAN_FIELD_COUNT * texelCount * texelCount)
	, myDisplacements(static_cast<size_t>(SHADER_TYPES_OCEAN_CASCADE_COUNT) * texelCount * texelCount)
{
	ENSUREF(std::has_single_bit(texelCount) && texelCount <= SHADER_TYPES_OCEAN_SIZE, "the sea's texels each way ({}) are a power of 2 of at most SHADER_TYPES_OCEAN_SIZE ({})", texelCount, SHADER_TYPES_OCEAN_SIZE);
	UInt4 sizes{texelCount, 0, 0, 0};
	Globals globals{};
	Bind(globals.waves, std::span(&myWaves, 1));
	Bind(globals.sizes, std::span(&sizes, 1));
	Bind(globals.spectrum, std::span(mySpectrum));
	Dispatch(SeaSpectrum, SHADER_TYPES_OCEAN_CASCADE_COUNT * texelCount, globals, executor);
}

void Sea::Update(double time, core::TaskExecutor& executor)
{
	SetTime(myWaves, time);
	UInt4 sizes{myTexelCount, 0, 0, 0};
	Globals globals{};
	Bind(globals.waves, std::span(&myWaves, 1));
	Bind(globals.sizes, std::span(&sizes, 1));
	Bind(globals.spectrum, std::span(mySpectrum));
	Bind(globals.fields, std::span(myFields));
	Bind(globals.displacements, std::span(myDisplacements));
	Dispatch(SeaRows, SHADER_TYPES_OCEAN_CASCADE_COUNT * myTexelCount, globals, executor);
	Dispatch(SeaColumns, SHADER_TYPES_OCEAN_CASCADE_COUNT * myTexelCount, globals, executor);
}

std::vector<glm::vec3> Sea::DisplacementsAt(std::span<const glm::vec2> places, core::TaskExecutor& executor) const
{
	std::vector<glm::vec4> queries(places.size());
	for (size_t placeIt = 0; placeIt < places.size(); placeIt++)
		queries[placeIt] = glm::vec4(places[placeIt], 0.0F, 0.0F);
	UInt4 sizes{myTexelCount, 0, 0, 0};
	Globals globals{};
	Bind(globals.waves, std::span(&myWaves, 1));
	Bind(globals.sizes, std::span(&sizes, 1));
	Bind(globals.displacements, std::span(myDisplacements));
	Bind(globals.queries, std::span(queries));
	Dispatch(SeaDisplacements, static_cast<uint32_t>(queries.size()), globals, executor);
	std::vector<glm::vec3> displacements(places.size());
	for (size_t placeIt = 0; placeIt < places.size(); placeIt++)
		displacements[placeIt] = glm::vec3(queries[placeIt]);
	return displacements;
}

std::vector<Sea::Height> Sea::HeightsAt(std::span<const glm::vec2> points, uint32_t stepCount, core::TaskExecutor& executor) const
{
	std::vector<glm::vec4> queries(points.size());
	for (size_t pointIt = 0; pointIt < points.size(); pointIt++)
		queries[pointIt] = glm::vec4(points[pointIt], 0.0F, 0.0F);
	UInt4 sizes{myTexelCount, stepCount, 0, 0};
	Globals globals{};
	Bind(globals.waves, std::span(&myWaves, 1));
	Bind(globals.sizes, std::span(&sizes, 1));
	Bind(globals.displacements, std::span(myDisplacements));
	Bind(globals.queries, std::span(queries));
	Dispatch(SeaHeights, static_cast<uint32_t>(queries.size()), globals, executor);
	std::vector<Height> heights(points.size());
	for (size_t pointIt = 0; pointIt < points.size(); pointIt++)
		heights[pointIt] = {.height = queries[pointIt].x, .miss = queries[pointIt].y};
	return heights;
}

} // namespace world::ocean
