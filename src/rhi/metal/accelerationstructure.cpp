// the Metal backend's acceleration structures (docs/backends-plan.md, step 7): MTL::AccelerationStructure objects, built,
// refit, compacted and copied on the command buffer's compute encoder (Metal 4's). rhi names a build's inputs by gpu
// address, as Metal 4's descriptors take them (to their buffer's end: metal::FindBuffer). a bottom level structure's triangles are
// Vulkan's (float3 positions, 32 bit indices or none, a 3x4 row major transform); a top level structure's instances are
// rhi's (Vulkan's 64 bytes, AccelerationStructureInstance), which a kernel converts into Metal's indirect instance
// descriptors in the build's scratch memory before the build (they may be written on the gpu: compaction rewrites their
// structure's id with a copy). a structure's address (GetDeviceAddress) is its resource id, what Metal's indirect
// instances name it by
#include <rhi/metal/backend.h>

#include <Metal/MTL4AccelerationStructure.hpp>

#include <rhi/accelerationstructure.h>
#include <rhi/commandencoder.h>
#include <rhi/device.h>
#include <rhi/rhi.h>

#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <cstdlib>
#include <mutex>
#include <string_view>
#include <utility>
#include <variant>
#include <vector>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(AccelerationStructure<kMetal>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(AccelerationStructure<kMetal>);

namespace metal
{

bool RayQueriesEnabled()
{
	static const bool kEnabled = []
	{
		// (as Vulkan's backend's, rhi::vk::RayQueriesEnabled: enabled unless SPEEDO_RAY_QUERY=0; the scene's choice whether
		// the shaders use them, starting with the BVHs on macOS)
		const char* rayQuery = std::getenv("SPEEDO_RAY_QUERY");
		return rayQuery == nullptr || std::string_view(rayQuery) != "0";
	}();
	return kEnabled;
}

} // namespace metal

namespace accelerationstructure
{

constexpr uint64_t kScratchAlignment = 256; // Metal's scratch offsets' (Device::GetLimits' accelerationStructureScratchAlignment)

[[nodiscard]] static uint64_t AlignUp(uint64_t value, uint64_t alignment)
{
	return (value + alignment - 1) & ~(alignment - 1);
}

// a top level build's scratch memory: the instances converted (Metal's indirect instance descriptors), their count (a
// uint), then Metal's own scratch
struct TopLevelScratch
{
	uint64_t instances = 0;
	uint64_t count = 0;
	uint64_t metal = 0;
};

[[nodiscard]] static TopLevelScratch TopLevelLayout(uint32_t instanceCount)
{
	TopLevelScratch layout;
	layout.count = AlignUp(uint64_t{instanceCount} * sizeof(MTL::IndirectAccelerationStructureInstanceDescriptor), 16);
	layout.metal = AlignUp(layout.count + sizeof(uint32_t), kScratchAlignment);
	return layout;
}

[[nodiscard]] static MTL::AccelerationStructureUsage Usage(AccelerationStructureBuildFlags flags) noexcept
{
	MTL::AccelerationStructureUsage usage = MTL::AccelerationStructureUsageNone;
	if (Any(flags & AccelerationStructureBuildFlags::kPreferFastBuild))
		usage |= MTL::AccelerationStructureUsagePreferFastBuild;
	if (Any(flags & AccelerationStructureBuildFlags::kAllowUpdate))
		usage |= MTL::AccelerationStructureUsageRefit;
	return usage;
}

// what rhi names by address as Metal 4 takes it: the address, to the end of the buffer it's in
[[nodiscard]] static MTL4::BufferRange RangeAt(uint64_t address)
{
	const auto [buffer, offset] = metal::FindBuffer(address);
	return MTL4::BufferRange::Make(address, buffer->length() - offset);
}

// a bottom level structure's descriptor (Metal 4's): its triangles, each geometry's buffers by address
[[nodiscard]] static MTL4::AccelerationStructureDescriptor* NewBottomLevel(
	std::span<const AccelerationStructureGeometry> geometries, AccelerationStructureBuildFlags flags)
{
	std::vector<NS::Object*> triangles;
	triangles.reserve(geometries.size());
	for (const auto& geometry : geometries)
	{
		const auto* input = std::get_if<AccelerationStructureTriangles>(&geometry);
		ENSUREF(input != nullptr, "a bottom level structure of instances");
		auto* descriptor = MTL4::AccelerationStructureTriangleGeometryDescriptor::alloc()->init();
		descriptor->setVertexBuffer(RangeAt(input->vertexAddress));
		descriptor->setVertexStride(input->vertexStride);
		descriptor->setVertexFormat(MTL::AttributeFormatFloat3);
		if (input->indexAddress != 0)
		{
			descriptor->setIndexBuffer(RangeAt(input->indexAddress));
			descriptor->setIndexType(MTL::IndexTypeUInt32);
		}
		if (input->transformAddress != 0)
		{
			descriptor->setTransformationMatrixBuffer(RangeAt(input->transformAddress));
			descriptor->setTransformationMatrixLayout(MTL::MatrixLayoutRowMajor); // Vulkan's 3x4 rows
		}
		descriptor->setTriangleCount(input->triangleCount);
		descriptor->setOpaque(input->opaque);
		triangles.push_back(descriptor);
	}
	auto* descriptor = MTL4::PrimitiveAccelerationStructureDescriptor::alloc()->init();
	descriptor->setGeometryDescriptors(NS::Array::array(triangles.data(), triangles.size()));
	descriptor->setUsage(Usage(flags));
	for (auto* triangle : triangles)
		triangle->release();
	return descriptor;
}

// a top level structure's descriptor (Metal 4's): count instances at most, Metal's indirect ones (and their count) in
// scratch at the layout's offsets (none for a size's query)
[[nodiscard]] static MTL4::AccelerationStructureDescriptor* NewTopLevel(
	uint32_t count, AccelerationStructureBuildFlags flags, uint64_t scratchAddress = 0)
{
	auto* descriptor = MTL4::IndirectInstanceAccelerationStructureDescriptor::alloc()->init();
	descriptor->setInstanceDescriptorType(MTL::AccelerationStructureInstanceDescriptorTypeIndirect);
	descriptor->setInstanceDescriptorStride(sizeof(MTL::IndirectAccelerationStructureInstanceDescriptor));
	descriptor->setMaxInstanceCount(count);
	descriptor->setUsage(Usage(flags));
	if (scratchAddress != 0)
	{
		const auto layout = TopLevelLayout(count);
		descriptor->setInstanceDescriptorBuffer(
			MTL4::BufferRange::Make(scratchAddress + layout.instances, uint64_t{count} * sizeof(MTL::IndirectAccelerationStructureInstanceDescriptor)));
		descriptor->setInstanceCountBuffer(MTL4::BufferRange::Make(scratchAddress + layout.count, sizeof(uint32_t)));
	}
	return descriptor;
}

// rhi's instances (Vulkan's) as Metal's indirect instance descriptors: the transform's rows as Metal's columns, the
// custom index as the user id (CommittedInstanceID), the mask, and the instance flags as Metal's options (the same bits:
// culling disabled, front facing flipped, opaque, not opaque). an instance without a structure (address 0) is masked out
// with another's structure in its place (the instances keep their indices, CommittedInstanceIndex); with none, none count
constexpr const char* kInstanceSource = R"(
#include <metal_stdlib>
using namespace metal;

struct VulkanInstance
{
	float transform[12];
	uint customIndexAndMask;
	uint shaderBindingTableOffsetAndFlags;
	ulong structureAddress;
};

struct MetalInstance
{
	packed_float3 columns[4];
	uint options;
	uint mask;
	uint intersectionFunctionTableOffset;
	uint userID;
	ulong accelerationStructureID;
};

kernel void ConvertInstances(
	device const VulkanInstance* source [[buffer(0)]],
	device MetalInstance* destination [[buffer(1)]],
	device uint* destinationCount [[buffer(2)]],
	constant uint& count [[buffer(3)]])
{
	ulong any = 0;
	for (uint instanceIt = 0; instanceIt < count && any == 0; instanceIt++)
		any = source[instanceIt].structureAddress;
	for (uint instanceIt = 0; instanceIt < count; instanceIt++)
	{
		VulkanInstance instance = source[instanceIt];
		MetalInstance converted;
		for (uint column = 0; column < 4; column++)
			converted.columns[column] = packed_float3(instance.transform[column], instance.transform[4 + column], instance.transform[8 + column]);
		converted.options = instance.shaderBindingTableOffsetAndFlags >> 24;
		converted.mask = instance.structureAddress != 0 ? instance.customIndexAndMask >> 24 : 0;
		converted.intersectionFunctionTableOffset = 0;
		converted.userID = instance.customIndexAndMask & 0xFFFFFF;
		converted.accelerationStructureID = instance.structureAddress != 0 ? instance.structureAddress : any;
		destination[instanceIt] = converted;
	}
	*destinationCount = any != 0 ? count : 0;
}
)";
static_assert(sizeof(AccelerationStructureInstance) == 64 && sizeof(MTL::IndirectAccelerationStructureInstanceDescriptor) == 72);

// the conversion's pipeline, the device's, made at its first top level build
[[nodiscard]] static MTL::ComputePipelineState* InstancePipeline(metal::AllocatorObject& allocator)
{
	std::scoped_lock lock{allocator.mutex};
	if (allocator.instancePipeline != nullptr)
		return allocator.instancePipeline;

	ZoneScopedN("AccelerationStructure::InstancePipeline");

	auto* source = NS::String::alloc()->init(kInstanceSource, NS::UTF8StringEncoding);
	auto* options = MTL::CompileOptions::alloc()->init();
	options->setLanguageVersion(MTL::LanguageVersion3_2);
	// by the device's Metal 4 compiler (metal::CompilerOf)
	auto* libraryDescriptor = MTL4::LibraryDescriptor::alloc()->init();
	libraryDescriptor->setSource(source);
	libraryDescriptor->setOptions(options);
	libraryDescriptor->setName(NS::String::string("ConvertInstances", NS::UTF8StringEncoding));
	auto* compiler = metal::CompilerOf(allocator.device);
	NS::Error* error = nullptr;
	MTL::Library* library = compiler->newLibrary(libraryDescriptor, &error);
	libraryDescriptor->release();
	options->release();
	source->release();
	ENSUREF(
		library != nullptr,
		"Failed to compile the acceleration structure instances' conversion: {}",
		error != nullptr ? error->localizedDescription()->utf8String() : "(no error)");
	auto* function = MTL4::LibraryFunctionDescriptor::alloc()->init();
	function->setLibrary(library);
	function->setName(NS::String::string("ConvertInstances", NS::UTF8StringEncoding));
	auto* pipelineDescriptor = MTL4::ComputePipelineDescriptor::alloc()->init();
	pipelineDescriptor->setComputeFunctionDescriptor(function);
	allocator.instancePipeline = compiler->newComputePipelineState(pipelineDescriptor, nullptr, &error);
	pipelineDescriptor->release();
	function->release();
	library->release();
	ENSUREF(
		allocator.instancePipeline != nullptr,
		"Failed to make the acceleration structure instances' conversion pipeline: {}",
		error != nullptr ? error->localizedDescription()->utf8String() : "(no error)");
	return allocator.instancePipeline;
}

} // namespace accelerationstructure

template <>
AccelerationStructure<kMetal>::AccelerationStructure(CreateDescType&& desc)
	: DeviceObject<AccelerationStructure<kMetal>>(std::forward<CreateDescType>(desc))
{
	const auto& structureDesc = GetDesc();
	ENSUREF(structureDesc.size > 0, "an acceleration structure of no size");
	myHandle = structureDesc.device->newAccelerationStructure(structureDesc.size);
	ENSUREF(myHandle != nullptr, "Failed to make a Metal acceleration structure of {} bytes", structureDesc.size);
	metal::MakeResident(structureDesc.device, myHandle);
	myHandle->setLabel(NS::String::string(structureDesc.name.c_str(), NS::UTF8StringEncoding));
	myAddress = myHandle->gpuResourceID()._impl;
}

template <>
void AccelerationStructure<kMetal>::Swap(AccelerationStructure& rhs) noexcept
{
	DeviceObject<AccelerationStructure<kMetal>>::Swap(rhs);
	std::swap(myBuffer, rhs.myBuffer);
	std::swap(myHandle, rhs.myHandle);
	std::swap(myAddress, rhs.myAddress);
}

template <>
AccelerationStructure<kMetal>::AccelerationStructure(AccelerationStructure&& other) noexcept
{
	Swap(other);
}

template <>
AccelerationStructure<kMetal>::~AccelerationStructure()
{
	if (!IsValid() || myHandle == nullptr)
		return;
	metal::EndResident(myHandle->device(), myHandle);
	myHandle->release();
}

template <>
AccelerationStructure<kMetal>& AccelerationStructure<kMetal>::operator=(AccelerationStructure&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
AccelerationStructureSizes AccelerationStructure<kMetal>::GetSizes(
	const Device<kMetal>& device,
	AccelerationStructureType type,
	std::span<const AccelerationStructureGeometry> geometries,
	AccelerationStructureBuildFlags flags)
{
	using namespace accelerationstructure;

	MTL4::AccelerationStructureDescriptor* descriptor = nullptr;
	uint64_t scratchBefore = 0;
	if (type == AccelerationStructureType::kTopLevel)
	{
		ENSUREF(geometries.size() == 1, "a top level structure of {} sets of instances (one)", geometries.size());
		const auto* instances = std::get_if<AccelerationStructureInstances>(geometries.data());
		ENSUREF(instances != nullptr, "a top level structure of triangles");
		descriptor = NewTopLevel(instances->count, flags);
		scratchBefore = TopLevelLayout(instances->count).metal;
	}
	else
		descriptor = NewBottomLevel(geometries, flags);
	const MTL::AccelerationStructureSizes sizes = static_cast<MTL::Device*>(device)->accelerationStructureSizes(descriptor);
	descriptor->release();
	return {
		.structureSize = sizes.accelerationStructureSize,
		.buildScratchSize = scratchBefore + sizes.buildScratchBufferSize,
		.updateScratchSize = scratchBefore + sizes.refitScratchBufferSize,
	};
}

template <>
void CommandEncoder<kMetal>::BuildAccelerationStructure(
	const AccelerationStructure<kMetal>& structure,
	std::span<const AccelerationStructureGeometry> geometries,
	AccelerationStructureBuildFlags flags,
	uint64_t scratchAddress,
	bool update) const
{
	ZoneScopedN("CommandEncoder::BuildAccelerationStructure");

	using namespace accelerationstructure;

	AccelerationStructureHandle<kMetal> handle = structure;
	ENSUREF(scratchAddress % kScratchAlignment == 0, "an acceleration structure build's scratch at {:#x} (256 bytes aligned)", scratchAddress);
	uint64_t metalScratch = scratchAddress;
	MTL4::AccelerationStructureDescriptor* descriptor = nullptr;
	const bool topLevel = structure.GetDesc().type == AccelerationStructureType::kTopLevel;
	if (topLevel)
	{
		ENSUREF(geometries.size() == 1, "a top level structure of {} sets of instances (one)", geometries.size());
		const auto* instances = std::get_if<AccelerationStructureInstances>(geometries.data());
		ENSUREF(instances != nullptr, "a top level structure of triangles");
		const auto layout = TopLevelLayout(instances->count);

		// the instances converted on the compute encoder, bound through its argument table (the next dispatch sets its own
		// state again: PrepareDispatch), the build after them
		auto* pipeline = InstancePipeline(*structure.GetDevice().GetAllocator());
		auto* compute = myCmd->ComputeEncoder();
		auto& table = *myCmd->Root().computeTable;
		compute->setComputePipelineState(pipeline);
		table.setAddress(instances->address, 0);
		table.setAddress(scratchAddress + layout.instances, 1);
		table.setAddress(scratchAddress + layout.count, 2);
		const uint32_t count = instances->count;
		table.setAddress(myCmd->UploadAddress(&count, sizeof(count)), 3);
		compute->dispatchThreads(MTL::Size::Make(1, 1, 1), MTL::Size::Make(1, 1, 1));
		compute->barrierAfterEncoderStages(MTL::StageDispatch, MTL::StageAccelerationStructure, MTL4::VisibilityOptionDevice);

		descriptor = NewTopLevel(instances->count, flags, scratchAddress);
		metalScratch += layout.metal;
	}
	else
		descriptor = NewBottomLevel(geometries, flags);

	// on the compute encoder, after the builds before it by the frame graph's barriers (the bottom levels a top level's
	// instances name resident by the device's set, see metal::ResidencySetOf)
	auto* encoder = myCmd->ComputeEncoder();
	const auto scratch = RangeAt(metalScratch);
	if (update)
		encoder->refitAccelerationStructure(handle, descriptor, nullptr, scratch);
	else
		encoder->buildAccelerationStructure(handle, descriptor, scratch);
	descriptor->release();
}

template <>
void CommandEncoder<kMetal>::CopyAccelerationStructure(
	const AccelerationStructure<kMetal>& source, const AccelerationStructure<kMetal>& destination, bool compact) const
{
	AccelerationStructureHandle<kMetal> from = source;
	AccelerationStructureHandle<kMetal> to = destination;
	auto* encoder = myCmd->ComputeEncoder();
	if (compact)
		encoder->copyAndCompactAccelerationStructure(from, to);
	else
		encoder->copyAccelerationStructure(from, to);
}

} // namespace rhi
