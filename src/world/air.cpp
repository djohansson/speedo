#include "air.h"
#include "slangkernels.h"

#include <core/taskexecutor.h>

// the kernels (air.generated.cpp, from air.slang): each runs its groups from varyingInput's start to its end
extern "C"
{
void AirShape(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void AirDetail(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void AirWeather(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
void AirTransmittances(ComputeVaryingInput* varyingInput, void* entryPointParams, void* globalParams);
}

namespace world::air
{

namespace
{

using Float4 = Vector<float, 4>;
static_assert(sizeof(Float4) == sizeof(glm::vec4));

using slangkernels::Bind;
using slangkernels::Dispatch;

// the kernels' global parameters: as air.slang declares them, in its order
struct Globals
{
	StructuredBuffer<AirMedium> medium;
	RWStructuredBuffer<uint32_t> shape;
	RWStructuredBuffer<uint32_t> detail;
	RWStructuredBuffer<Float4> weather;
	RWStructuredBuffer<Float4> queries;
};

constexpr size_t kShapeTexelCount = static_cast<size_t>(SHADER_TYPES_CLOUD_SHAPE_SIZE) * SHADER_TYPES_CLOUD_SHAPE_SIZE * SHADER_TYPES_CLOUD_SHAPE_SIZE;
constexpr size_t kDetailTexelCount = static_cast<size_t>(SHADER_TYPES_CLOUD_DETAIL_SIZE) * SHADER_TYPES_CLOUD_DETAIL_SIZE * SHADER_TYPES_CLOUD_DETAIL_SIZE;
constexpr size_t kWeatherTexelCount = static_cast<size_t>(SHADER_TYPES_CLOUD_WEATHER_SIZE) * SHADER_TYPES_CLOUD_WEATHER_SIZE;

// a value as a half float holds it (IEEE 754's binary16, rounded to the nearest, ties to even, as the gpu's half float
// images take what a kernel writes)
float AsHalf(float value)
{
	return static_cast<float>(static_cast<_Float16>(value));
}

} // namespace

Air::Air(const AirMedium& medium, core::TaskExecutor& executor)
	: myMedium(medium)
	, myShape(kShapeTexelCount)
	, myDetail(kDetailTexelCount)
	, myWeather(kWeatherTexelCount)
{
	Globals globals{};
	Bind(globals.medium, std::span(&myMedium, 1));
	Bind(globals.shape, std::span(myShape));
	Bind(globals.detail, std::span(myDetail));
	Dispatch(AirShape, SHADER_TYPES_CLOUD_SHAPE_SIZE * SHADER_TYPES_CLOUD_SHAPE_SIZE, globals, executor);
	Dispatch(AirDetail, SHADER_TYPES_CLOUD_DETAIL_SIZE * SHADER_TYPES_CLOUD_DETAIL_SIZE, globals, executor);
	InternalMakeWeather(executor);
}

void Air::SetMedium(const AirMedium& medium, core::TaskExecutor& executor)
{
	bool weather = medium.clouds.cloudShape[3] != myMedium.clouds.cloudShape[3];
	myMedium = medium;
	if (weather)
		InternalMakeWeather(executor);
}

void Air::InternalMakeWeather(core::TaskExecutor& executor)
{
	Globals globals{};
	Bind(globals.medium, std::span(&myMedium, 1));
	Bind(globals.weather, std::span(myWeather));
	Dispatch(AirWeather, SHADER_TYPES_CLOUD_WEATHER_SIZE, globals, executor);
	for (auto& texel : myWeather)
		texel = glm::vec4(AsHalf(texel.x), AsHalf(texel.y), AsHalf(texel.z), AsHalf(texel.w));
}

std::vector<glm::vec3> Air::TransmittancesAlong(std::span<const Segment> segments, core::TaskExecutor& executor) const
{
	std::vector<glm::vec4> queries(segments.size() * 2);
	for (size_t segmentIt = 0; segmentIt < segments.size(); segmentIt++)
	{
		queries[segmentIt * 2] = glm::vec4(segments[segmentIt].from, 0.0F);
		queries[(segmentIt * 2) + 1] = glm::vec4(segments[segmentIt].to, 0.0F);
	}
	Globals globals{};
	Bind(globals.medium, std::span(&myMedium, 1));
	Bind(globals.shape, std::span(myShape));
	Bind(globals.detail, std::span(myDetail));
	Bind(globals.weather, std::span(myWeather));
	Bind(globals.queries, std::span(queries));
	Dispatch(AirTransmittances, static_cast<uint32_t>(segments.size()), globals, executor);
	std::vector<glm::vec3> transmittances(segments.size());
	for (size_t segmentIt = 0; segmentIt < segments.size(); segmentIt++)
		transmittances[segmentIt] = glm::vec3(queries[segmentIt * 2]);
	return transmittances;
}

} // namespace world::air
