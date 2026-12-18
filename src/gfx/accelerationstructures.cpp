#include "accelerationstructures.h"

#include <gfx/shaders/types/gi.h>
#include <gfx/shaders/types/slots.h>

#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <cstddef>
#include <cstring>
#include <format>
#include <print>
#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

namespace accelerationstructures
{

// address rounded up to alignment (a power of two, or 0 for none)
[[nodiscard]] static uint64_t AlignUp(uint64_t address, uint64_t alignment)
{
	return alignment > 0 ? (address + alignment - 1) & ~(alignment - 1) : address;
}

// a build's scratch memory of size bytes, which may start past its address to be aligned (see ScratchAddress)
[[nodiscard]] static Buffer CreateScratch(Device& device, std::string_view name, uint64_t size)
{
	return Buffer(BufferCreateDesc{
		device.CreateDeviceObjectCreateDesc(name),
		std::max<uint64_t>(size + device.GetLimits().accelerationStructureScratchAlignment, 1),
		BufferUsage::kStorage | BufferUsage::kDeviceAddress,
		MemoryProperty::kDeviceLocal});
}

[[nodiscard]] static uint64_t ScratchAddress(const Device& device, const Buffer& scratch, uint64_t offset = 0)
{
	return AlignUp(scratch.GetDeviceAddress() + offset, device.GetLimits().accelerationStructureScratchAlignment);
}

// the top level structures' instances: what doesn't move, what does, the glass that doesn't and the glass that does
constexpr uint32_t kInstanceCount = 4;
// what moves is refit each frame
constexpr AccelerationStructureBuildFlags kMovingFlags =
	AccelerationStructureBuildFlags::kPreferFastBuild | AccelerationStructureBuildFlags::kAllowUpdate;

// what doesn't move: traced most, built once, then compacted (see RecordCompaction)
constexpr AccelerationStructureBuildFlags kStaticFlags =
	AccelerationStructureBuildFlags::kPreferFastTrace | AccelerationStructureBuildFlags::kAllowCompaction;

// a build's writes, read by the next build (a top level structure reads its bottom level ones), or by ray queries
static void BuildBarrier(const CommandEncoder& encoder)
{
	encoder.Barrier(
		PipelineStage::kAccelerationStructureBuild,
		Access::kAccelerationStructureWrite,
		PipelineStage::kAccelerationStructureBuild | PipelineStage::kAllCommands,
		Access::kAccelerationStructureRead);
}

} // namespace accelerationstructures

std::vector<AccelerationStructureGeometry> AccelerationStructures::StaticGeometries(bool glass) const
{
	constexpr uint64_t kTransformSize = 12 * sizeof(float);
	std::vector<AccelerationStructureGeometry> geometries;
	uint64_t vertices = myInputs.vertices->GetDeviceAddress();
	uint64_t indices = myInputs.indices->GetDeviceAddress();
	// the glass's transforms after what doesn't move's
	const auto& inputs = glass ? myInputs.glassGeometries : myInputs.staticGeometries;
	uint64_t transforms = myInputs.transforms->GetDeviceAddress() + (glass ? myInputs.staticGeometries.size() * kTransformSize : 0);
	for (size_t geometryIt = 0; geometryIt < inputs.size(); geometryIt++)
	{
		const auto& geometry = inputs[geometryIt];
		geometries.emplace_back(AccelerationStructureTriangles{
			.vertexAddress = vertices,
			.vertexStride = myInputs.vertexStride,
			.vertexCount = myInputs.vertexCount,
			.indexAddress = indices + (static_cast<uint64_t>(geometry.first) * sizeof(uint32_t)),
			.transformAddress = transforms + (geometryIt * kTransformSize),
			.triangleCount = geometry.triangleCount,
			.opaque = geometry.opaque});
	}
	return geometries;
}

std::vector<AccelerationStructureGeometry> AccelerationStructures::MovingGeometries(uint32_t frameIndex, bool glass) const
{
	constexpr uint32_t kCornerSize = 4 * sizeof(float);
	std::vector<AccelerationStructureGeometry> geometries;
	uint64_t corners = myInputs.movingCorners[frameIndex].GetDeviceAddress();
	for (const auto& geometry : glass ? myInputs.movingGlassGeometries : myInputs.movingGeometries)
		geometries.emplace_back(AccelerationStructureTriangles{
			.vertexAddress = corners + (static_cast<uint64_t>(geometry.first) * kCornerSize),
			.vertexStride = kCornerSize,
			.vertexCount = geometry.triangleCount * 3,
			.triangleCount = geometry.triangleCount,
			.opaque = geometry.opaque});
	return geometries;
}

AccelerationStructures::AccelerationStructures(Device& device, std::string_view name, Inputs&& inputs)
	: myDevice(device)
	, myInputs(std::move(inputs))
{
	ZoneScopedN("gfx::AccelerationStructures");

	using namespace accelerationstructures;

	// an instance's custom index (what moves' first geometry among all) has 24 bits
	constexpr uint32_t kCustomIndexCount = 1U << 24U;
	auto staticGeometryCount = static_cast<uint32_t>(myInputs.staticGeometries.size());
	ENSUREF(staticGeometryCount < kCustomIndexCount, "{}: more geometries than a ray query instance's custom index holds ({})", name, kCustomIndexCount);
	auto triangleCount = [](const std::vector<Geometry>& geometries)
	{
		uint64_t count = 0;
		for (const auto& geometry : geometries)
			count += geometry.triangleCount;
		return count;
	};

	if (!myInputs.staticGeometries.empty())
	{
		auto geometries = StaticGeometries();
		myStaticSizes = AccelerationStructure::GetSizes(device, AccelerationStructureType::kBottomLevel, geometries, kStaticFlags);
		myStatic.emplace(AccelerationStructureCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} (static structure)", name)), AccelerationStructureType::kBottomLevel,
			myStaticSizes.structureSize});
	}
	if (!myInputs.glassGeometries.empty())
	{
		auto geometries = StaticGeometries(true);
		myGlassSizes = AccelerationStructure::GetSizes(
			device, AccelerationStructureType::kBottomLevel, geometries, AccelerationStructureBuildFlags::kPreferFastTrace);
		myGlass.emplace(AccelerationStructureCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} (glass structure)", name)), AccelerationStructureType::kBottomLevel,
			myGlassSizes.structureSize});
	}
	bool moves = !myInputs.movingCorners.empty() && !myInputs.movingGeometries.empty();
	if (moves)
		myMovingSizes = AccelerationStructure::GetSizes(device, AccelerationStructureType::kBottomLevel, MovingGeometries(0), kMovingFlags);
	bool glassMoves = !myInputs.movingCorners.empty() && !myInputs.movingGlassGeometries.empty();
	if (glassMoves)
		myMovingGlassSizes =
			AccelerationStructure::GetSizes(device, AccelerationStructureType::kBottomLevel, MovingGeometries(0, true), kMovingFlags);
	std::array<AccelerationStructureGeometry, 1> instanceGeometry{AccelerationStructureInstances{.address = 0, .count = kInstanceCount}};
	myTopLevelSizes = AccelerationStructure::GetSizes(device, AccelerationStructureType::kTopLevel, instanceGeometry, AccelerationStructureBuildFlags::kPreferFastTrace);
	auto alignment = device.GetLimits().accelerationStructureScratchAlignment;
	myMovingGlassScratchOffset = AlignUp(std::max(myMovingSizes.buildScratchSize, myMovingSizes.updateScratchSize), alignment);
	myTopLevelScratchOffset =
		AlignUp(myMovingGlassScratchOffset + std::max(myMovingGlassSizes.buildScratchSize, myMovingGlassSizes.updateScratchSize), alignment);

	if (staticGeometryCount + myInputs.movingGeometries.size() > 0)
		std::println(
			"{}: ray query structures of {} triangles that don't move ({} geometries, {:.1f} MB) and {} that do ({} geometries, {:.1f} MB a frame)",
			name, triangleCount(myInputs.staticGeometries), staticGeometryCount, static_cast<double>(myStaticSizes.structureSize) / (1 << 20),
			triangleCount(myInputs.movingGeometries), myInputs.movingGeometries.size(), static_cast<double>(myMovingSizes.structureSize) / (1 << 20));
	if (myGlass)
		std::println(
			"{}: a ray query structure of {} transmissive triangles ({} geometries, {:.1f} MB)", name, triangleCount(myInputs.glassGeometries),
			myInputs.glassGeometries.size(), static_cast<double>(myGlassSizes.structureSize) / (1 << 20));
	if (glassMoves)
		std::println(
			"{}: a ray query structure of {} transmissive triangles that move ({} geometries, {:.1f} MB a frame)", name,
			triangleCount(myInputs.movingGlassGeometries), myInputs.movingGlassGeometries.size(),
			static_cast<double>(myMovingGlassSizes.structureSize) / (1 << 20));

	for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
	{
		if (moves)
			myMoving.emplace_back(AccelerationStructureCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("{} (moving structure {})", name, frameIt)), AccelerationStructureType::kBottomLevel,
				myMovingSizes.structureSize});
		if (glassMoves)
			myMovingGlass.emplace_back(AccelerationStructureCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("{} (moving glass structure {})", name, frameIt)),
				AccelerationStructureType::kBottomLevel, myMovingGlassSizes.structureSize});
		myTopLevels.emplace_back(AccelerationStructureCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} (top level structure {})", name, frameIt)), AccelerationStructureType::kTopLevel,
			myTopLevelSizes.structureSize});
		myScratch.push_back(CreateScratch(
			device, std::format("{} (structures' scratch {})", name, frameIt), myTopLevelScratchOffset + myTopLevelSizes.buildScratchSize));

		// what doesn't move, what moves as the frame index's structure has it, the glass, and the glass that moves as the frame
		// index's structure has it (the shaders tell them apart by their index)
		std::array<AccelerationStructureInstance, kInstanceCount> instances{};
		instances[0].customIndexAndMask = SHADER_TYPES_BVH_TRACE_MASK_STATIC << 24U;
		instances[0].structureAddress = myStatic ? myStatic->GetDeviceAddress() : 0;
		static_assert(SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING == 1 && SHADER_TYPES_BVH_TRACE_INSTANCE_GLASS == 2 && SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING_GLASS == 3);
		instances[1].customIndexAndMask = staticGeometryCount | (SHADER_TYPES_BVH_TRACE_MASK_MOVING << 24U);
		instances[1].structureAddress = moves ? myMoving.back().GetDeviceAddress() : 0;
		auto glassFirst = staticGeometryCount + static_cast<uint32_t>(myInputs.movingGeometries.size());
		instances[2].customIndexAndMask = glassFirst | (SHADER_TYPES_BVH_TRACE_MASK_GLASS << 24U);
		instances[2].structureAddress = myGlass ? myGlass->GetDeviceAddress() : 0;
		auto movingGlassFirst = glassFirst + static_cast<uint32_t>(myInputs.glassGeometries.size());
		ENSUREF(movingGlassFirst < kCustomIndexCount, "{}: more geometries than a ray query instance's custom index holds ({})", name, kCustomIndexCount);
		instances[3].customIndexAndMask = movingGlassFirst | (SHADER_TYPES_BVH_TRACE_MASK_GLASS << 24U);
		instances[3].structureAddress = glassMoves ? myMovingGlass.back().GetDeviceAddress() : 0;
		auto& instanceBuffer = myInstances.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} (instances {})", name, frameIt)),
			sizeof(instances),
			BufferUsage::kAccelerationStructureInput | BufferUsage::kDeviceAddress | BufferUsage::kTransferDestination, // see RecordCompaction
			MemoryProperty::kHostVisible});
		auto memory = instanceBuffer.Map();
		std::memcpy(memory.data(), instances.data(), sizeof(instances));
		instanceBuffer.Flush(0, sizeof(instances));
		instanceBuffer.Unmap();
	}
}

AccelerationStructures::~AccelerationStructures() = default;

std::shared_ptr<Buffer> AccelerationStructures::RecordBuild(CommandBufferHandle cmd)
{
	ZoneScopedN("gfx::AccelerationStructures::RecordBuild");

	using namespace accelerationstructures;

	CommandEncoder encoder(cmd);
	std::shared_ptr<Buffer> scratch;
	// the glass's after what doesn't move's, in the one scratch buffer
	uint64_t glassScratchOffset = AlignUp(myStaticSizes.buildScratchSize, myDevice.GetLimits().accelerationStructureScratchAlignment);
	if (myStatic || myGlass)
		scratch = std::make_shared<Buffer>(
			CreateScratch(myDevice, std::format("{} scratch", myStatic ? myStatic->GetName() : myGlass->GetName()), glassScratchOffset + myGlassSizes.buildScratchSize));
	if (myGlass)
		encoder.BuildAccelerationStructure(
			*myGlass, StaticGeometries(true), AccelerationStructureBuildFlags::kPreferFastTrace, ScratchAddress(myDevice, *scratch, glassScratchOffset));
	if (myStatic)
	{
		myCompactedSizeQuery.emplace(QueryPoolCreateDesc{
			myDevice.CreateDeviceObjectCreateDesc(std::format("{} compacted size", myStatic->GetName())), 1, rhi::QueryType::kAccelerationStructureCompactedSize});
		myCompactedSizeQuery->Reset(cmd, 0, 1);
		encoder.BuildAccelerationStructure(
			*myStatic,
			StaticGeometries(),
			kStaticFlags,
			ScratchAddress(myDevice, *scratch));
	}
	for (uint32_t frameIt = 0; frameIt < myScratch.size(); frameIt++)
		RecordMovingBuild(encoder, frameIt, false);
	BuildBarrier(encoder);
	if (myCompactedSizeQuery)
		encoder.WriteAccelerationStructureCompactedSize(*myStatic, *myCompactedSizeQuery, 0);
	for (uint32_t frameIt = 0; frameIt < myTopLevels.size(); frameIt++)
		RecordTopLevelBuild(encoder, frameIt);
	BuildBarrier(encoder);
	return scratch;
}

void AccelerationStructures::RecordUpdate(CommandBufferHandle cmd, uint32_t frameIndex)
{
	if (myMoving.empty() && myMovingGlass.empty())
		return;

	ZoneScopedN("gfx::AccelerationStructures::RecordUpdate");

	using namespace accelerationstructures;

	CommandEncoder encoder(cmd);
	RecordMovingBuild(encoder, frameIndex, true);
	BuildBarrier(encoder);
	RecordTopLevelBuild(encoder, frameIndex);
	BuildBarrier(encoder);
}

void AccelerationStructures::RecordMovingBuild(const CommandEncoder& encoder, uint32_t frameIndex, bool update)
{
	using namespace accelerationstructures;

	if (!myMoving.empty())
		encoder.BuildAccelerationStructure(
			myMoving[frameIndex], MovingGeometries(frameIndex), kMovingFlags, ScratchAddress(myDevice, myScratch[frameIndex]), update);
	if (!myMovingGlass.empty())
		encoder.BuildAccelerationStructure(
			myMovingGlass[frameIndex], MovingGeometries(frameIndex, true), kMovingFlags,
			ScratchAddress(myDevice, myScratch[frameIndex], myMovingGlassScratchOffset), update);
}

void AccelerationStructures::RecordTopLevelBuild(const CommandEncoder& encoder, uint32_t frameIndex)
{
	std::array<AccelerationStructureGeometry, 1> instances{
		AccelerationStructureInstances{.address = myInstances[frameIndex].GetDeviceAddress(), .count = accelerationstructures::kInstanceCount}};
	encoder.BuildAccelerationStructure(
		myTopLevels[frameIndex], instances, AccelerationStructureBuildFlags::kPreferFastTrace,
		accelerationstructures::ScratchAddress(myDevice, myScratch[frameIndex], myTopLevelScratchOffset));
}

bool AccelerationStructures::CanCompact()
{
	if (!myCompactedSizeQuery)
		return false;
	std::array<std::optional<uint64_t>, 1> size;
	myCompactedSizeQuery->Read(0, size);
	myCompactedSize = size[0].value_or(0);
	return myCompactedSize > 0;
}

std::shared_ptr<void> AccelerationStructures::RecordCompaction(CommandBufferHandle cmd)
{
	ZoneScopedN("gfx::AccelerationStructures::RecordCompaction");

	using namespace accelerationstructures;

	ENSURE(myCompactedSizeQuery && myCompactedSize > 0);
	std::println(
		"{}: compacted from {:.1f} MB to {:.1f} MB", myStatic->GetName(), static_cast<double>(myStaticSizes.structureSize) / (1 << 20),
		static_cast<double>(myCompactedSize) / (1 << 20));
	AccelerationStructure compacted(AccelerationStructureCreateDesc{
		myDevice.CreateDeviceObjectCreateDesc(myStatic->GetName()), AccelerationStructureType::kBottomLevel, myCompactedSize});
	CommandEncoder encoder(cmd);
	encoder.CopyAccelerationStructure(*myStatic, compacted, true);
	BuildBarrier(encoder);
	// the instances name it from now on: written in order with the frames, which build top level structures from them
	uint64_t address = compacted.GetDeviceAddress();
	for (const auto& instances : myInstances)
		encoder.UpdateBuffer(instances, offsetof(AccelerationStructureInstance, structureAddress), std::as_bytes(std::span(&address, 1)));
	encoder.Barrier(PipelineStage::kTransfer, Access::kTransferWrite, PipelineStage::kAccelerationStructureBuild, Access::kShaderRead);
	for (uint32_t frameIt = 0; frameIt < myTopLevels.size(); frameIt++)
		RecordTopLevelBuild(encoder, frameIt);
	BuildBarrier(encoder);
	auto previous = std::make_shared<std::pair<AccelerationStructure, QueryPool>>(std::move(*myStatic), std::move(*myCompactedSizeQuery));
	myStatic = std::move(compacted);
	myCompactedSizeQuery.reset();
	return previous;
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
