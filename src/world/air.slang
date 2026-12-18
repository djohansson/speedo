// the air on the cpu (see world/air.h): the clouds' images made by the gpu's own functions (shaders/clouds.h), and the
// transmittance between points (shaders/transmittance.h), compiled to C++ by slang's c++ target, the math of core
// (world/slangmath.cpp), so that it is the same to the bit on every platform. the images hold what the gpu's do, rounded
// as they are: the shape's and the detail's 8 bits a channel (packed, r the lowest), the weather's half floats (rounded on
// the host, world/air.cpp); read as the gpu's sampler reads them

module air;

#include <world/shaders/transmittance.h>

StructuredBuffer<AirMedium> gAirMedium;
// the shape's texels (SHADER_TYPES_CLOUD_SHAPE_SIZE each way, x fastest, then y, then z) and the detail's
// (_DETAIL_SIZE), each four 8 bit channels; the weather's (_WEATHER_SIZE each way, x fastest)
RWStructuredBuffer<uint> gAirShape;
RWStructuredBuffer<uint> gAirDetail;
RWStructuredBuffer<float4> gAirWeather;
// per query, two: the segment's ends (xyz, meters, the world's), the first overwritten with its transmittance (rgb)
RWStructuredBuffer<float4> gAirQueries;

// a texel's channels (0 to 1) as an 8 bit unorm image holds them, packed, and back
uint AirPack(float4 v)
{
	uint4 bytes = uint4(round(saturate(v) * 255.0));
	return bytes.x | (bytes.y << 8u) | (bytes.z << 16u) | (bytes.w << 24u);
}

float4 AirUnpack(uint packed)
{
	return float4(uint4(packed, packed >> 8u, packed >> 16u, packed >> 24u) & 255u) * (1.0 / 255.0);
}

// the shape's texels, a group a row (x) of a slice: groupId.x is z times the size plus y
[shader("compute")]
[numthreads(1, 1, 1)]
void AirShape(uint3 groupId: SV_GroupID)
{
	const uint size = SHADER_TYPES_CLOUD_SHAPE_SIZE;
	uint y = groupId.x % size;
	uint z = groupId.x / size;
	for (uint x = 0u; x < size; x++)
		gAirShape[groupId.x * size + x] = AirPack(CloudShapeNoise((float3(x, y, z) + 0.5) / float(size)));
}

// the detail's, as the shape's
[shader("compute")]
[numthreads(1, 1, 1)]
void AirDetail(uint3 groupId: SV_GroupID)
{
	const uint size = SHADER_TYPES_CLOUD_DETAIL_SIZE;
	uint y = groupId.x % size;
	uint z = groupId.x / size;
	for (uint x = 0u; x < size; x++)
		gAirDetail[groupId.x * size + x] = AirPack(CloudDetailNoise((float3(x, y, z) + 0.5) / float(size)));
}

// the weather's, a group a row (y), by the shape's irregularity (the medium's)
[shader("compute")]
[numthreads(1, 1, 1)]
void AirWeather(uint3 groupId: SV_GroupID)
{
	const uint size = SHADER_TYPES_CLOUD_WEATHER_SIZE;
	float irregularity = gAirMedium[0].clouds.cloudShape.w;
	for (uint x = 0u; x < size; x++)
		gAirWeather[groupId.x * size + x] = CloudWeather((float2(x, groupId.x) + 0.5) / float(size), irregularity);
}

// the images as the gpu's sampler reads them (linear, repeating; see gfx's CloudImages): its texel i of n at texture
// coordinate (i + 0.5) / n, the corners about a coordinate blended by its place between them (but for the gpu's filter's
// fixed point weights). the sizes are powers of 2
struct AirImages : ICloudImages
{
	float4 Weather(float2 uv)
	{
		const uint size = SHADER_TYPES_CLOUD_WEATHER_SIZE;
		float2 at = uv * float(size) - 0.5;
		float2 cell = floor(at);
		float2 f = at - cell;
		int2 first = int2(cell);
		float4 corners[4];
		for (uint corner = 0u; corner < 4u; corner++)
		{
			uint2 texel = uint2((first + int2(corner & 1u, corner >> 1u)) & int(size - 1u));
			corners[corner] = gAirWeather[texel.y * size + texel.x];
		}
		return lerp(lerp(corners[0], corners[1], f.x), lerp(corners[2], corners[3], f.x), f.y);
	}

	float4 Shape(float3 uvw)
	{
		return Volume(gAirShape, SHADER_TYPES_CLOUD_SHAPE_SIZE, uvw);
	}

	float4 Detail(float3 uvw)
	{
		return Volume(gAirDetail, SHADER_TYPES_CLOUD_DETAIL_SIZE, uvw);
	}

	static float4 Volume(RWStructuredBuffer<uint> texels, uint size, float3 uvw)
	{
		float3 at = uvw * float(size) - 0.5;
		float3 cell = floor(at);
		float3 f = at - cell;
		int3 first = int3(cell);
		float4 corners[8];
		for (uint corner = 0u; corner < 8u; corner++)
		{
			uint3 texel = uint3((first + int3(corner & 1u, (corner >> 1u) & 1u, corner >> 2u)) & int(size - 1u));
			corners[corner] = AirUnpack(texels[(texel.z * size + texel.y) * size + texel.x]);
		}
		float4 near = lerp(lerp(corners[0], corners[1], f.x), lerp(corners[2], corners[3], f.x), f.y);
		float4 far = lerp(lerp(corners[4], corners[5], f.x), lerp(corners[6], corners[7], f.x), f.y);
		return lerp(near, far, f.z);
	}
};

// the transmittance along segments, a group each
[shader("compute")]
[numthreads(1, 1, 1)]
void AirTransmittances(uint3 groupId: SV_GroupID)
{
	AirImages images;
	float3 from = gAirQueries[groupId.x * 2u].xyz;
	float3 to = gAirQueries[groupId.x * 2u + 1u].xyz;
	gAirQueries[groupId.x * 2u] = float4(AirTransmittance(images, gAirMedium[0], from, to), 0.0);
}
