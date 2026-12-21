#pragma once

#include <array>
#include <cstdint>
#include <type_traits>

// rhi's backend neutral vocabulary: what the code above rhi (gfx) uses to describe resources and work, converted to
// the backend's own types inside the backend (see rhi/vulkan/convert.h)

// bitwise operators for a flags enum (one whose enumerators are bits)
#define RHI_FLAGS(E) \
	[[nodiscard]] constexpr E operator|(E lhs, E rhs) noexcept \
	{ \
		return static_cast<E>(static_cast<std::underlying_type_t<E>>(lhs) | static_cast<std::underlying_type_t<E>>(rhs)); \
	} \
	[[nodiscard]] constexpr E operator&(E lhs, E rhs) noexcept \
	{ \
		return static_cast<E>(static_cast<std::underlying_type_t<E>>(lhs) & static_cast<std::underlying_type_t<E>>(rhs)); \
	} \
	constexpr E& operator|=(E& lhs, E rhs) noexcept { return lhs = lhs | rhs; } \
	[[nodiscard]] constexpr bool Any(E flags) noexcept { return static_cast<std::underlying_type_t<E>>(flags) != 0; }

namespace rhi
{

enum class Format : uint8_t
{
	kUndefined,
	kR8G8B8A8Unorm,
	kR8G8B8A8Srgb,
	kB8G8R8A8Unorm,
	kB8G8R8A8Srgb,
	kR8G8B8Unorm,
	kB8G8R8Unorm,
	kA2R10G10B10UnormPack32,
	kA2B10G10R10UnormPack32,
	kR16G16B16A16Sfloat,
	kR16Sfloat,
	kD32Sfloat,
	kD32SfloatS8Uint,
	kD24UnormS8Uint,
	kBC1RgbUnorm,
	kBC1RgbSrgb,
	kBC3Unorm,
	kBC3Srgb,
	kBC4Unorm,
	kBC5Unorm,
	kBC7Unorm,
	kBC7Srgb,
	kR32Sfloat, // from here on not serialized (the values before are)
	kR32G32B32A32Sfloat,
	kR16G16Sfloat,
	kR32G32Sfloat,
	kR32G32Uint,
	kB10G11R11UfloatPack32, // three unsigned floats in 32 bits (Vulkan names a packed format's components from its top bits)
};

enum class ImageLayout : uint8_t
{
	kUndefined,
	kGeneral,
	kColorAttachment,
	kDepthStencilAttachment,
	kShaderReadOnly,
	kTransferSource,
	kTransferDestination,
	kPresent,
};

enum class ImageTiling : uint8_t
{
	kOptimal,
	kLinear,
};

enum class ImageAspect : uint8_t
{
	kNone = 0,
	kColor = 1U << 0U,
	kDepth = 1U << 1U,
	kStencil = 1U << 2U,
};
RHI_FLAGS(ImageAspect)

enum class ImageUsage : uint8_t
{
	kNone = 0,
	kTransferSource = 1U << 0U,
	kTransferDestination = 1U << 1U,
	kSampled = 1U << 2U,
	kStorage = 1U << 3U,
	kColorAttachment = 1U << 4U,
	kDepthStencilAttachment = 1U << 5U,
};
RHI_FLAGS(ImageUsage)

enum class BufferUsage : uint16_t
{
	kNone = 0,
	kTransferSource = 1U << 0U,
	kTransferDestination = 1U << 1U,
	kUniform = 1U << 2U,
	kStorage = 1U << 3U,
	kIndex = 1U << 4U,
	kVertex = 1U << 5U,
	kIndirect = 1U << 6U, // indirect draws' commands (see CommandEncoder::DrawIndexedIndirect)
	// ray queries' (DeviceLimits::rayQuery): a buffer whose address is read (Buffer::GetDeviceAddress), one an acceleration
	// structure lives in, and one a build reads its triangles or instances from (see AccelerationStructure)
	kDeviceAddress = 1U << 7U,
	kAccelerationStructureStorage = 1U << 8U,
	kAccelerationStructureInput = 1U << 9U,
};
RHI_FLAGS(BufferUsage)

enum class MemoryProperty : uint8_t
{
	kNone = 0,
	kDeviceLocal = 1U << 0U,
	kHostVisible = 1U << 1U,
	kHostCoherent = 1U << 2U,
};
RHI_FLAGS(MemoryProperty)

enum class FormatFeature : uint8_t
{
	kNone = 0,
	kSampled = 1U << 0U,
	kColorAttachment = 1U << 1U,
	kDepthStencilAttachment = 1U << 2U,
	kTransferSource = 1U << 3U,
	kTransferDestination = 1U << 4U,
	// written by shaders as a storage image declared without a format (write only: Vulkan's StorageImageWriteWithoutFormat),
	// so that the image's format may be the device's choice
	kStorageWrite = 1U << 5U,
};
RHI_FLAGS(FormatFeature)

enum class LoadOp : uint8_t
{
	kLoad,
	kClear,
	kDontCare,
};

enum class StoreOp : uint8_t
{
	kStore,
	kDontCare,
};

// how a render target's commands are recorded: in the command buffer that begins it, or in secondary command buffers
enum class SubpassContents : uint8_t
{
	kInline,
	kSecondaryCommandBuffers,
};

enum class PipelineBindPoint : uint8_t
{
	kGraphics,
	kCompute,
};

enum class PipelineStage : uint16_t
{
	kNone = 0,
	kTopOfPipe = 1U << 0U,
	kTransfer = 1U << 1U,
	kVertexShader = 1U << 2U,
	kFragmentShader = 1U << 3U,
	kComputeShader = 1U << 4U,
	kColorAttachmentOutput = 1U << 5U,
	kAllGraphics = 1U << 6U,
	kAllCommands = 1U << 7U,
	kBottomOfPipe = 1U << 8U,
	kHost = 1U << 9U, // the host's reads and writes of mapped memory
	kEarlyFragmentTests = 1U << 10U, // depth and stencil tests (and attachment loads) before fragment shading
	kLateFragmentTests = 1U << 11U, // the same after it (and attachment stores)
	kDrawIndirect = 1U << 12U, // where indirect draws read their commands and counts
	kAccelerationStructureBuild = 1U << 13U, // acceleration structure builds (see CommandEncoder::BuildAccelerationStructure)
};
RHI_FLAGS(PipelineStage)

enum class Access : uint16_t
{
	kNone = 0,
	kShaderRead = 1U << 0U,
	kShaderWrite = 1U << 1U,
	kTransferRead = 1U << 2U,
	kTransferWrite = 1U << 3U,
	kHostWrite = 1U << 4U,
	kIndexRead = 1U << 5U,
	kHostRead = 1U << 6U,
	kColorAttachmentRead = 1U << 7U,
	kColorAttachmentWrite = 1U << 8U,
	kDepthStencilAttachmentRead = 1U << 9U,
	kDepthStencilAttachmentWrite = 1U << 10U,
	kIndirectCommandRead = 1U << 11U, // indirect draws' commands and counts
	// an acceleration structure's, by ray queries and builds (its writes are builds', see CommandEncoder::BuildAccelerationStructure)
	kAccelerationStructureRead = 1U << 12U,
	kAccelerationStructureWrite = 1U << 13U,
};
RHI_FLAGS(Access)

// where an image view's channel comes from (see ImageViewCreateDesc::components)
enum class ComponentSwizzle : uint8_t
{
	kIdentity, // the same channel
	kZero,
	kOne,
	kR,
	kG,
	kB,
	kA,
};

// what the indices of a draw form
enum class PrimitiveTopology : uint8_t
{
	kTriangleList,
	kLineList,
	kPointList,
};

// how a draw's output to a color attachment combines with what the attachment holds
enum class BlendMode : uint8_t
{
	kOpaque, // replaces it
	kAlpha, // source alpha over: color * a + target * (1 - a)
	kNone, // leaves it as it is (writes nothing to it)
	kAdd, // color + target, alpha too (e.g. the accumulation of weighted blended transparency)
	kMultiplyInverse, // target * (1 - color) (e.g. the revealage of weighted blended transparency)
	kMultiplyMax, // target * color, and the greater alpha (e.g. what layers of glass let through, and the nearest's depth)
};

// the color attachments a graphics pipeline's blend modes cover (see GraphicsPipelineVariant)
constexpr size_t kMaxColorAttachments = 4;

// how a pipeline tests depth, which is reversed (1 at the near plane, 0 at the far, as the projections make it: float depth
// keeps its precision with the distance then): kNearer passes nearer fragments (greater) and writes theirs where a blend
// mode is kOpaque (see GraphicsPipelineVariant); kEqual passes those at the depth a pre-pass wrote, without writing
// (greater or equal, which tolerates a pipeline computing a position a hair nearer), so each pixel is shaded once
enum class DepthTest : uint8_t
{
	kNearer,
	kEqual,
};

// what a graphics pipeline is created for, beyond its layout and render target (see Pipeline::BindPipelineAuto): its
// topology, a blend mode per color attachment of the render target (it writes depth only if one of them is kOpaque:
// the others test depth but don't write it; without color attachments, if the first is), and which of the layout's
// vertex and fragment entry points it runs (each by its order among the layout's of its stage), for layouts with several
struct GraphicsPipelineVariant
{
	PrimitiveTopology topology = PrimitiveTopology::kTriangleList;
	std::array<BlendMode, kMaxColorAttachments> blend{};
	uint8_t vertexShader = 0;
	uint8_t fragmentShader = 0;
	DepthTest depthTest = DepthTest::kNearer;
	// the value of the shaders' specialization constant 0 (what it means is the shaders' business; 0 by default)
	uint16_t specialization = 0;

	bool operator==(const GraphicsPipelineVariant&) const = default;
};
static_assert(std::has_unique_object_representations_v<GraphicsPipelineVariant>);

// which of a layout's compute entry points (by their order in it) a compute pipeline runs (see Pipeline::BindPipelineAuto)
struct ComputePipelineVariant
{
	uint16_t entryPoint = 0;
	// the value of the shaders' specialization constant 0, as GraphicsPipelineVariant::specialization
	uint16_t specialization = 0;

	bool operator==(const ComputePipelineVariant&) const = default;
};
static_assert(std::has_unique_object_representations_v<ComputePipelineVariant>);

// which winding faces the viewer (see CullMode). a mirroring transform reverses the winding, so its draws use kClockwise
enum class FrontFace : uint8_t
{
	kCounterClockwise,
	kClockwise,
};

// which faces rasterization discards: front faces are counter-clockwise (see FrontFace)
enum class CullMode : uint8_t
{
	kNone,
	kFront,
	kBack,
};

enum class IndexType : uint8_t
{
	kUint16,
	kUint32,
};

enum class SemaphoreType : uint8_t
{
	kBinary,
	kTimeline,
};

enum class Filter : uint8_t
{
	kNearest,
	kLinear,
};

enum class AddressMode : uint8_t
{
	kRepeat,
	kMirroredRepeat,
	kClampToEdge,
	kClampToBorder,
};

struct SamplerDesc
{
	Filter magFilter = Filter::kLinear;
	Filter minFilter = Filter::kLinear;
	Filter mipmapFilter = Filter::kLinear;
	AddressMode addressModeU = AddressMode::kRepeat;
	AddressMode addressModeV = AddressMode::kRepeat;
	AddressMode addressModeW = AddressMode::kRepeat;
	float mipLodBias = 0.0F;
	float maxAnisotropy = 1.0F; // anisotropic filtering if above 1
	float minLod = 0.0F;
	float maxLod = 1000.0F;

	[[nodiscard]] bool operator==(const SamplerDesc&) const = default; // by field: it has padding
};

struct Extent3d;

struct Extent2d
{
	uint32_t width = 0;
	uint32_t height = 0;

	// implicit: a 2D extent is a 3D one a slice deep
	[[nodiscard]] constexpr operator Extent3d() const noexcept;//NOLINT(google-explicit-constructor)
	[[nodiscard]] bool operator==(const Extent2d&) const = default;
};

// an image's (or a mip level's): a depth above 1 is a 3D image's, a volume's
struct Extent3d
{
	uint32_t width = 0;
	uint32_t height = 0;
	uint32_t depth = 1;

	// one slice's extent: all of a 2D image
	[[nodiscard]] constexpr Extent2d Slice() const noexcept { return {.width = width, .height = height}; }
	[[nodiscard]] bool operator==(const Extent3d&) const = default;
};

constexpr Extent2d::operator Extent3d() const noexcept
{
	return {.width = width, .height = height};
}

// a format's texel block: the texels its byteCount bytes hold, 4x4 for the block compressed formats, else one. byteCount
// is 0 where a texel isn't one run of bytes in a copy (a combined depth stencil format, whose aspects copy apart) and for
// kUndefined
struct FormatBlock
{
	uint32_t width = 1;
	uint32_t height = 1;
	uint32_t byteCount = 0;
};

//NOLINTBEGIN(readability-magic-numbers): the formats' own sizes
[[nodiscard]] constexpr FormatBlock BlockOf(Format format) noexcept
{
	switch (format)
	{
	case Format::kR16Sfloat:
		return {.byteCount = 2};
	case Format::kR8G8B8Unorm:
	case Format::kB8G8R8Unorm:
		return {.byteCount = 3};
	case Format::kR8G8B8A8Unorm:
	case Format::kR8G8B8A8Srgb:
	case Format::kB8G8R8A8Unorm:
	case Format::kB8G8R8A8Srgb:
	case Format::kA2R10G10B10UnormPack32:
	case Format::kA2B10G10R10UnormPack32:
	case Format::kD32Sfloat:
	case Format::kR32Sfloat:
	case Format::kR16G16Sfloat:
	case Format::kB10G11R11UfloatPack32:
		return {.byteCount = 4};
	case Format::kR16G16B16A16Sfloat:
	case Format::kR32G32Sfloat:
	case Format::kR32G32Uint:
		return {.byteCount = 8};
	case Format::kR32G32B32A32Sfloat:
		return {.byteCount = 16};
	case Format::kBC1RgbUnorm:
	case Format::kBC1RgbSrgb:
	case Format::kBC4Unorm:
		return {.width = 4, .height = 4, .byteCount = 8};
	case Format::kBC3Unorm:
	case Format::kBC3Srgb:
	case Format::kBC5Unorm:
	case Format::kBC7Unorm:
	case Format::kBC7Srgb:
		return {.width = 4, .height = 4, .byteCount = 16};
	case Format::kUndefined:
	case Format::kD32SfloatS8Uint:
	case Format::kD24UnormS8Uint:
		return {};
	}
	return {};
}
//NOLINTEND(readability-magic-numbers)

// the bytes an extent of format takes packed: its rows of blocks, and its slices, each right after the one before (as
// a copy reads a buffer given no row length)
// a format's aspects: depth and/or stencil for the depth formats, color for the others (kUndefined's too, as Vulkan's
// backend had it)
[[nodiscard]] constexpr bool HasDepthComponent(Format format) noexcept
{
	return format == Format::kD32Sfloat || format == Format::kD32SfloatS8Uint || format == Format::kD24UnormS8Uint;
}

[[nodiscard]] constexpr bool HasStencilComponent(Format format) noexcept
{
	return format == Format::kD32SfloatS8Uint || format == Format::kD24UnormS8Uint;
}

[[nodiscard]] constexpr bool HasColorComponent(Format format) noexcept
{
	return !HasDepthComponent(format) && !HasStencilComponent(format);
}

[[nodiscard]] constexpr ImageAspect AspectOf(Format format) noexcept
{
	if (HasColorComponent(format))
		return ImageAspect::kColor;
	auto aspect = ImageAspect::kNone;
	if (HasDepthComponent(format))
		aspect |= ImageAspect::kDepth;
	if (HasStencilComponent(format))
		aspect |= ImageAspect::kStencil;
	return aspect;
}

[[nodiscard]] constexpr uint64_t PackedByteCount(Format format, Extent3d extent) noexcept
{
	auto block = BlockOf(format);
	auto columnCount = uint64_t{(extent.width + block.width - 1) / block.width};
	auto rowCount = uint64_t{(extent.height + block.height - 1) / block.height};
	return columnCount * rowCount * extent.depth * block.byteCount;
}

struct Viewport
{
	float x = 0.0F;
	float y = 0.0F;
	float width = 0.0F;
	float height = 0.0F;
	float minDepth = 0.0F;
	float maxDepth = 1.0F;
};

struct Rect
{
	int32_t x = 0;
	int32_t y = 0;
	uint32_t width = 0;
	uint32_t height = 0;
};

// a color (rgba) or a depth and stencil value, by what the cleared image holds (depth 0: the far plane, see DepthTest)
struct ClearValue
{
	std::array<float, 4> color{};
	float depth = 0.0F;
	uint32_t stencil = 0;
};

// what of the frame runs on the compute queue by default, beside the graphics queue's work, where the device runs one
// apart (DeviceLimits::asyncComputeWork): of the sets measured on the platform's gpus, the one that gave the shortest
// frame (docs/backends-plan.md, "Async compute")
enum class AsyncComputeWork : uint8_t
{
	// the volumes' march and its resolve (gfx's Clouds and Clouds Resolve passes): PC's gpus, every vendor's (measured on
	// NVIDIA's with Vulkan; the others' the user's call)
	kVolumes,
	// the indirect lighting's kernels and the traced shadows' (gfx's GI pass and the shadows' chain): Apple's (measured
	// on Metal)
	kTracing,
};

// the device limits (and optional features) the code above rhi needs
struct DeviceLimits
{
	uint64_t maxStorageBufferRange = 0; // in bytes
	uint32_t maxPerStageSampledImages = 0;
	uint32_t maxDrawIndirectCount = 0; // draws per indirect draw
	uint32_t maxImageDimension2d = 0; // texels along either side of a 2D image
	uint32_t maxImageDimension3d = 0; // texels along any side of a 3D image
	float timestampPeriod = 0.0F; // nanoseconds per timestamp tick (see QueryPool)
	// how many timestamps a query pool holds at most, where the device says: a Metal 4 counter heap holds 4096 (Metal, and
	// KosmicKrisp, whose query pools are such heaps), which is then a profiler's ring (kProfilerTimestampCount elsewhere)
	uint32_t maxTimestampQueryCount = UINT32_MAX;
	bool drawIndirectCount = false; // CommandEncoder::DrawIndexedIndirectCount
	// the count is emulated, at a cost per call and per slot of its maxDrawCount rather than per draw made (KosmicKrisp:
	// Metal has no draw count indirect, see CLAUDE.md, "The gpu's culling")
	bool drawIndirectCountEmulated = false;
	// graphics pipelines are created one at a time (KosmicKrisp: a creation compiles its kernels' Metal source in the
	// process's one Metal compiler service, which fails past about 8 GB, and each of the forward fragment kernels takes
	// over 4 GB of it: FragmentMain and FragmentTransparent created side by side lost the service, and the pipelines
	// with it, VK_ERROR_INVALID_SHADER_NV. compute pipelines' kernels are smaller, and created side by side as elsewhere)
	bool graphicsPipelinesSerial = false;
	// the shaders' specialization constant takes any value at a pipeline's creation (Vulkan's specialization constants,
	// Metal's function constants). without (D3D12: DXIL has none), each value is code compiled ahead for every entry
	// point that reads the constant, and only the values a layout's configuration names exist (rhi::ShaderSet::
	// specializations): what specializes by more than those is left generic there. revisit if HLSL gets them, or the
	// shader compiler names the values per entry point
	bool specializationConstants = false;
	// ray queries against acceleration structures (VK_KHR_ray_query, see AccelerationStructure), where the device has them
	// and SPEEDO_RAY_QUERY isn't 0 (see rhi::vk RayQueriesEnabled): whether the shaders use them is the scene's choice
	bool rayQuery = false;
	uint32_t accelerationStructureScratchAlignment = 0; // of a build's scratch address, in bytes
	// the compute queue's work runs beside the graphics queue's, on the same resources, with timeline waits between them,
	// where the compute queue is a queue apart and the device was made for it (RHIInitializationData::asyncCompute; see
	// docs/backends-plan.md, "Async compute"): Metal's resources are shared by its queues, with no layouts; D3D12's
	// compute queue takes no render target or depth layout (the graphics queue moves an image out of those for it, see
	// gfx's FrameGraph::Execute), and its general layout is a queue's own (see generalLayoutShared); Vulkan's resources
	// are shared by its families at once where its compute family is apart (see Device::GetSharedQueueFamilies; elsewhere
	// its compute queue is the graphics queue)
	bool asyncCompute = false;
	// what of the frame runs on the compute queue there by default (see AsyncComputeWork): the platform's gpus', by their
	// vendor (rhi's AsyncComputeWorkOf)
	AsyncComputeWork asyncComputeWork = AsyncComputeWork::kVolumes;
	// images have layouts, which a transition changes in memory (Vulkan, D3D12): to another queue, it is a write. Metal's
	// have none (an image's layout is rhi's bookkeeping, its transition a barrier in its own queue's work)
	bool imageLayouts = true;
	// an image in the general layout may be used by any queue. without (D3D12: its general layout is a queue type's own
	// common layout, since storage images are sampled in it and no layout both queues take allows both), an image in it
	// moves to another queue by a hand-off: CommandEncoder::ReleaseOwnership on the queue holding it, then
	// AcquireOwnership on the other, in a submission that waits for the release's
	bool generalLayoutShared = true;
	// where the device runs async compute, a kernel holding much local memory a thread (several KB: arrays indexed by a
	// variable, spills) may run on one queue while the other has work. without (D3D12: NVIDIA's driver loses the device
	// past about 5.4 KB a thread, see docs/notes/rhi.md, "Queues"), a frame whose kernels hold that much stays on the
	// graphics queue: gfx's while its shaders traverse the BVHs (software ray queries, see Renderer)
	bool asyncLargeLocalMemory = true;
};

// the shader stages a shader, binding or push constant range is used in
enum class ShaderStage : uint16_t
{
	kNone = 0,
	kVertex = 1U << 0U,
	kTessellationControl = 1U << 1U,
	kTessellationEvaluation = 1U << 2U,
	kGeometry = 1U << 3U,
	kFragment = 1U << 4U,
	kCompute = 1U << 5U,
	kRayGeneration = 1U << 6U,
	kAnyHit = 1U << 7U,
	kClosestHit = 1U << 8U,
	kMiss = 1U << 9U,
	kIntersection = 1U << 10U,
	kCallable = 1U << 11U,
	kAllGraphics = kVertex | kTessellationControl | kTessellationEvaluation | kGeometry | kFragment,
	kAll = 0xfffU,
};
RHI_FLAGS(ShaderStage)

enum class DescriptorType : uint8_t
{
	kSampler,
	kCombinedImageSampler,
	kSampledImage,
	kStorageImage,
	kUniformTexelBuffer,
	kStorageTexelBuffer,
	kUniformBuffer,
	kStorageBuffer,
	kUniformBufferDynamic,
	kStorageBufferDynamic,
	kInputAttachment,
	kInlineUniformBlock, // its count is the block's size in bytes
	kAccelerationStructure,
};

// how many descriptors of a type a descriptor pool holds
struct DescriptorPoolSize
{
	DescriptorType type{};
	uint32_t count = 0;
};

// what presenting a frame says about the swapchain
enum class PresentResult : uint8_t
{
	kSuccess,
	kSuboptimal, // presented, but the swapchain no longer matches the surface exactly
	kOutOfDate, // not presented: the swapchain must be recreated
	kError,
};

// how a swapchain hands its images to the display (see Swapchain::Configure)
enum class PresentationMode : uint8_t
{
	kFifo, // in order, one per vertical blank: always supported
	kFifoRelaxed, // as fifo, but a frame that misses its vertical blank is shown at once (may tear then)
	kMailbox, // one per vertical blank, the newest: a newer frame replaces the one waiting (no tearing)
	kImmediate, // at once, without waiting for the vertical blank (may tear)
	kCount,
};

} // namespace rhi
