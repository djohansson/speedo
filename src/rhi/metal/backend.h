#pragma once

// the Metal backend's own objects behind its opaque handles (rhi/metal/types.inl), for its sources alone
#include <rhi/shaderset.h>
#include <rhi/types.h>

#include <Foundation/Foundation.hpp>
#include <Metal/Metal.hpp>
#include <QuartzCore/QuartzCore.hpp>

#include <array>
#include <atomic>
#include <condition_variable>
#include <cstdint>
#include <memory>
#include <mutex>
#include <string>
#include <optional>
#include <string_view>
#include <utility>
#include <vector>

namespace rhi::metal
{

struct CommandPoolObject;

// what a command buffer's commit reports once its commands are done (the queue's feedback, see Queue::Submit), shared
// with what waits on them: the timestamps and compacted sizes written in it (QueryPool::Read)
struct Completion
{
	std::atomic<bool> done{false};
};

// the argument tables' capacities: Metal's buffer, texture and sampler slots a stage takes
inline constexpr NS::UInteger kArgumentTableBufferCount = 31;
inline constexpr NS::UInteger kArgumentTableTextureCount = 31;
inline constexpr NS::UInteger kArgumentTableSamplerCount = 16;

// a command buffer: Metal 4's, recorded into an allocator of its own (both its pool's, reused once its commands are done:
// CommandPool::Reset), the encoder open on it (one at a time: a compute one, which copies and builds acceleration
// structures too, or a render pass's; ended when the commands' kind changes, and at End), the argument tables its
// commands bind through (Metal 4 binds nothing on the encoder), and what was bound for the next dispatch or draw
struct CommandBufferObject
{
	CommandPoolObject* pool = nullptr; // its pool's (none for a secondary)
	MTL4::CommandBuffer* commandBuffer = nullptr; // the pool's (none for a secondary)
	MTL4::CommandAllocator* allocator = nullptr; // the pool's (none for a secondary)
	// a secondary's: the primary whose render pass it records in, into its open render encoder (Metal has no secondary
	// command buffers: what a secondary records is recorded inline, ExecuteCommands left nothing to do)
	CommandBufferObject* primary = nullptr;
	std::shared_ptr<Completion> completion = std::make_shared<Completion>();
	bool ended = false; // its endCommandBuffer called (End, or the submit: once)
	bool committed = false; // by a submit (Queue::Submit): its completion comes then, else it's done when freed
	MTL4::ComputeCommandEncoder* computeEncoder = nullptr; // while open (the command buffer's)
	MTL4::RenderCommandEncoder* renderEncoder = nullptr; // while open (a render target's pass, Begin to End)
	// a render target's pass begun, its encoder made at its first command (RenderEncoder, or EndEncoders for a pass of
	// clears alone: retained until then)
	MTL4::RenderPassDescriptor* pendingRenderPass = nullptr;
	// the argument tables (the pool's, retained there): the compute encoder's, and a render pass's vertex and fragment
	// stages' (apart: a clear binds a vertex and a fragment buffer at the same slot). an encoder takes a table when it
	// begins and its bindings at each dispatch or draw
	MTL4::ArgumentTable* computeTable = nullptr;
	MTL4::ArgumentTable* vertexTable = nullptr;
	MTL4::ArgumentTable* fragmentTable = nullptr;
	// what the commands bind as bytes (push constants, pushed sets, the clears' and blits' constants: Metal 4 has no
	// setBytes), copied into the pool's upload chunks (shared, resident), the last one's next free byte
	std::vector<MTL::Buffer*> uploads;
	uint64_t uploadUsed = 0;
	// timestamps asked for between encoders, written where the next encoder begins (see WriteTimestamp), or at the end
	std::vector<std::pair<MTL4::CounterHeap*, NS::UInteger>> pendingTimestamps;
	// the passes being recorded (CrashBreadcrumb's: the frame graph's), innermost last, so that a failed command buffer's
	// report names them (commandpool::ReportError): an encoder made meanwhile is labelled by them, and one open when a pass
	// begins takes its name as a debug group, popped at the pass's end or before the encoder ends, whichever is first
	// (Metal's debug groups must balance within an encoder)
	struct Breadcrumb
	{
		std::string name;
		MTL4::CommandEncoder* encoder = nullptr; // the one it was pushed on, while it's open
	};
	std::vector<Breadcrumb> breadcrumbs;
	// every pass's name recorded, for a failed command buffer's report (Metal 4's feedback names no encoder)
	std::string passes;
	MTL::ComputePipelineState* computePipeline = nullptr; // bound (the pipeline's, not retained)
	std::array<uint64_t, 3> computeThreadGroupSize{1, 1, 1}; // the bound compute pipeline's (Dispatch's group size)
	MTL::RenderPipelineState* renderPipeline = nullptr; // bound (the pipeline's, not retained)
	MTL::DepthStencilState* depthStencil = nullptr; // the bound render pipeline's (the pipeline's, not retained)
	MTL::PrimitiveType primitiveType = MTL::PrimitiveTypeTriangle; // the bound render pipeline's
	struct IndexBinding
	{
		MTL::Buffer* buffer = nullptr; // bound (not retained)
		uint64_t offset = 0;
		bool wide = true; // 32 bit indices, else 16
	} indices;
	std::vector<uint8_t> pushConstants; // bound at pushConstantSlot (the layout's, see PipelineLayoutObject)
	uint32_t pushConstantSlot = 0;
	struct SetBinding
	{
		MTL::Buffer* argumentBuffer = nullptr; // the set's (the pipeline's, not retained)
		uint64_t offset = 0;
		std::vector<uint8_t> pushed; // a pushed set's argument buffer (Pipeline::InternalPushDescriptorSet), uploaded
	};
	std::vector<SetBinding> sets; // by slot (the buffer index the layout gives the set, see PipelineLayoutObject)
	// the render encoder's state as CommandEncoder set it, which a clear inside the pass (RenderTarget::ClearRect, a draw)
	// sets again after its own: none until set in the pass (the encoder's defaults: the whole attachment)
	std::optional<MTL::Viewport> viewport;
	std::optional<MTL::ScissorRect> scissor;
	MTL::CullMode cullMode = MTL::CullModeNone;
	uint32_t stencilReference = 0;
	// what the commands read from but nothing else holds (CommandEncoder::UpdateBuffer's data): resident by the
	// device's set, released with the command buffer, once its commands are done (see commandpool::Free)
	std::vector<MTL::Buffer*> transients;

	void EndEncoders();
	// the compute encoder: dispatches, copies and fills, acceleration structure builds (a secondary's is its primary's)
	MTL4::ComputeCommandEncoder* ComputeEncoder();
	// a render pass (a render target's Begin), open until its End: its encoder made at the first command that needs it
	// (RenderEncoder: a secondary's is its primary's)
	void BeginRenderPass(MTL4::RenderPassDescriptor* descriptor);
	[[nodiscard]] MTL4::RenderCommandEncoder* RenderEncoder();
	// the encoder open (none, the compute one or the render one)
	[[nodiscard]] MTL4::CommandEncoder* OpenEncoder() const;
	// an encoder begun now labelled by the passes being recorded (see breadcrumbs)
	void LabelEncoder(MTL4::CommandEncoder* encoder) const;
	// a pass's breadcrumb begun and ended (CrashBreadcrumb; a secondary's are its primary's)
	void BeginBreadcrumb(std::string_view name);
	void EndBreadcrumb();
	// bytes copied where the gpu reads them until the command buffer is done: an upload chunk and their offset in it (16
	// byte aligned, as constant buffers take them), or their gpu address
	[[nodiscard]] std::pair<MTL::Buffer*, uint64_t> Upload(const void* data, size_t size);
	[[nodiscard]] MTL::GPUAddress UploadAddress(const void* data, size_t size)
	{
		const auto [buffer, offset] = Upload(data, size);
		return buffer->gpuAddress() + offset;
	}
	// a timestamp of the gpu's clock into heap at index, where the commands recorded so far are done (step 5: Metal 4's
	// counter heaps), in the open encoder or between encoders
	void WriteTimestamp(MTL4::CounterHeap* heap, NS::UInteger index);
	// the pending timestamps written in the encoder just begun, or (none begun before the end) the command buffer
	void WritePendingTimestamps(MTL4::CommandEncoder* begun);
	// the command buffer this one's commands are in (a secondary's is its primary's)
	[[nodiscard]] CommandBufferObject& Root() noexcept { return primary != nullptr ? *primary : *this; }
};

// a query pool of timestamps (a Metal 4 counter heap of the gpu's timestamps, an entry each query: Metal 4 writes them
// anywhere, CommandBufferObject::WriteTimestamp) or of acceleration structures' compacted sizes (a shared buffer of them, 8
// bytes a query), and per query the completion of the command buffer that wrote it (done once that's done)
struct QueryPoolObject
{
	std::mutex mutex; // the queries' (written while recording, read by the profiler's Collect)
	MTL4::CounterHeap* heap = nullptr; // a pool of timestamps' (retained)
	MTL::Buffer* sizes = nullptr; // a pool of compacted sizes' (retained, shared, resident)
	double nanosecondsPerTick = 1.0; // the heap's timestamps' (Device::queryTimestampFrequency's)
	std::vector<std::shared_ptr<Completion>> queries; // none: never written (reads none)
};

// a command pool: the queue its command buffers are committed to, and what they are recorded with, kept for the next
// ones once theirs are done: Metal 4's command buffers and allocators, the argument tables, and the upload chunks
// (resident by the device's set while the pool lives). a command buffer freed (CommandPool::Reset) gives them back
// retired, until its commands are done (its completion): the frame loop resets the pool of two frames before, waiting
// only for the frame its slot last held (four frames before, see WindowedApplication::Draw), and Metal 3's command
// buffers, which Metal retained while they ran, hid that; an allocator reset while its commands run corrupts them
// (the first frame's command buffer timed out, MTL4CommandQueueErrorTimeout)
struct CommandPoolObject
{
	struct Retired
	{
		std::shared_ptr<Completion> completion; // none: never committed (done)
		MTL4::CommandBuffer* commandBuffer = nullptr;
		MTL4::CommandAllocator* allocator = nullptr;
		std::vector<MTL4::ArgumentTable*> tables;
		std::vector<MTL::Buffer*> uploads;
		std::vector<MTL::Buffer*> transients; // resident until released (retained)
	};
	std::vector<Retired> retired;

	MTL4::CommandQueue* queue = nullptr; // the queue's (not retained)
	MTL::Device* device = nullptr; // the queue's (not retained)
	std::vector<MTL4::CommandBuffer*> commandBuffers; // free (retained)
	std::vector<MTL4::CommandAllocator*> allocators; // free (retained)
	std::vector<MTL4::ArgumentTable*> tables; // free (retained)
	std::vector<MTL::Buffer*> uploads; // free (retained)

	~CommandPoolObject();
	// the retired whose commands are done back to the free lists (their allocators reset, their transients released)
	void Recycle();
	[[nodiscard]] MTL4::ArgumentTable* TakeTable();
	[[nodiscard]] MTL::Buffer* TakeUpload();
};

// a pipeline: a compute pipeline state, or a render pipeline state with its depth stencil state (Metal keeps them apart)
// and the primitives its draws make (Metal's draws name them)
struct PipelineObject
{
	MTL::ComputePipelineState* computePipeline = nullptr; // retained
	std::array<uint64_t, 3> threadGroupSize{1, 1, 1}; // a compute pipeline's entry point's (its numthreads)
	MTL::RenderPipelineState* renderPipeline = nullptr; // retained
	MTL::DepthStencilState* depthStencil = nullptr; // retained
	MTL::PrimitiveType primitiveType = MTL::PrimitiveTypeTriangle;
};

// a descriptor set layout's flag (DescriptorSetLayoutCreateDesc::flags): its descriptors pushed at each bind
inline constexpr uint32_t kDescriptorSetLayoutPush = 1U;

// a descriptor set layout: an argument buffer's (tier 2), of 8 byte entries (a buffer's gpu address, a texture's,
// sampler's or acceleration structure's resource id), binding b at 8 times the counts of the bindings before it, as
// slang lays out a parameter block's fields in their declaration order (see docs/backends-plan.md)
struct DescriptorSetLayoutObject
{
	static constexpr uint32_t kEntrySize = 8;

	struct Binding
	{
		uint32_t binding = 0;
		rhi::DescriptorType type{};
		uint32_t count = 0;
		uint32_t offset = 0; // in bytes, in the argument buffer
	};
	std::vector<Binding> bindings; // by binding
	uint32_t size = 0; // the argument buffer's, in bytes
	bool push = false;

	[[nodiscard]] const Binding& Find(uint32_t binding) const;
};

// a descriptor set: its part of an argument buffer (each array of sets is a buffer of its own, see DescriptorSetArray),
// and what it references, which a dispatch makes resident
struct DescriptorSetObject
{
	MTL::Buffer* argumentBuffer = nullptr; // retained, shared storage
	uint64_t offset = 0;
};

// a pipeline layout: no object in Metal, but where its code takes each set and the push constants: their slots, the
// buffer indices slang gave them (by declaration order, see rhi::kNoShaderSlot), the same for every entry point of the
// layout's shader set
struct PipelineLayoutObject
{
	uint32_t pushConstantSize = 0;
	uint32_t pushConstantSlot = 0;
	std::vector<uint32_t> setSlots; // by set index (kNoShaderSlot for a set the layout hasn't)

	[[nodiscard]] uint32_t SetSlot(uint32_t set) const;
};

// an image view: a texture view of the image's texture (a format, its levels, a swizzle)
struct ImageViewObject
{
	MTL::Texture* texture = nullptr; // retained
};

// rhi's format as Metal's (image.cpp): fails hard for one Metal hasn't (24 bit color, depth 24 stencil 8 on Apple's
// gpus)
[[nodiscard]] MTL::PixelFormat ToMetal(Format format);

// a swapchain: its window's CAMetalLayer, and its images, textures of its own (render target, storage and blit usage,
// as Vulkan's swapchain images have: a drawable's texture is no storage image), each copied into the layer's next
// drawable when it is presented (Queue::Present)
struct SwapchainObject
{
	CA::MetalLayer* layer = nullptr; // the swapchain's surface (not retained here)
	MTL4::CommandQueue* presentQueue = nullptr; // the queue the layer's residency set was added to (its first present's)
	std::vector<MTL::Texture*> textures; // retained

	// the presents' ids (from 1, Queue::Present's) and the last a drawable's presented handler reported (shown or
	// dropped: the frame is off the display's queue either way), which Swapchain::WaitPresent waits for. shared with the
	// handlers, which may run after the swapchain is gone
	struct Presents
	{
		std::mutex mutex;
		std::condition_variable presentedChanged;
		uint64_t submitted = 0;
		uint64_t presented = 0;
	};
	std::shared_ptr<Presents> presents = std::make_shared<Presents>();
};

// the device's allocator (Device::GetAllocator, rhi's per device object of the backend's): the device heaps are made from
// (no allocator of Metal's own: a resource not placed in a memory block is the device's), its residency set and its
// Metal 4 compiler (see metal::ResidencySetOf, metal::CompilerOf: found by the Metal device where that is all a caller
// has), and what its top level builds convert their instances with
struct AllocatorObject
{
	MTL::Device* device = nullptr; // the device's (not retained)
	MTL::ResidencySet* residencySet = nullptr; // retained
	bool residencyChanged = false; // since its last commit (residencyMutex's)
	std::mutex residencyMutex;
	MTL4::Compiler* compiler = nullptr; // retained
	// the pipelines' binary archive (Metal 4 step 6: an install's, made when it was packaged, or SPEEDO_METAL_ARCHIVE's),
	// which pipelines come from where it holds them (NewComputePipeline, NewRenderPipeline), and what it held and missed
	MTL4::Archive* archive = nullptr; // retained, none without one
	std::atomic<uint32_t> archiveHits{0};
	std::atomic<uint32_t> archiveMisses{0};
	// recording one (SPEEDO_METAL_ARCHIVE_RECORD: scripts/package.ps1): the compiler's pipelines serialized into it as the
	// device goes
	MTL4::PipelineDataSetSerializer* serializer = nullptr; // retained, none unless recording
	std::string recordPath;
	// what top level builds convert their instances with (accelerationstructure.cpp), made at the first (retained)
	std::mutex mutex;
	MTL::ComputePipelineState* instancePipeline = nullptr;

	explicit AllocatorObject(MTL::Device* device);
	AllocatorObject(const AllocatorObject&) = delete;
	AllocatorObject& operator=(const AllocatorObject&) = delete;
	~AllocatorObject();
};

// the buffers by their gpu addresses (every Buffer<kMetal>'s while it lives), for what rhi names by address (an
// acceleration structure build's inputs and scratch memory) as Metal takes it: a buffer and an offset in it
void RegisterBuffer(MTL::Buffer* buffer);
void UnregisterBuffer(MTL::Buffer* buffer) noexcept;
[[nodiscard]] std::pair<MTL::Buffer*, uint64_t> FindBuffer(uint64_t address);

// each device's allocator object by its Metal device (every Device<kMetal>'s while it lives), for what has no more
// than the Metal device (a library's compile begun before its module's object, a resource released as the device goes)
void RegisterDevice(AllocatorObject& allocator);
void UnregisterDevice(MTL::Device* device) noexcept;

// the device's compiler, which makes every library and pipeline (Metal 4 step 3): asynchronously for a library (see
// ShaderModuleObject), and for a pipeline where the executor's task making it waits
[[nodiscard]] MTL4::Compiler* CompilerOf(MTL::Device* device);

// a pipeline from the device's archive where it holds it, else compiled by its compiler (a miss, counted and reported as
// the device goes: a pipeline the packaged scenes didn't make, or a gpu the archive wasn't made for); failing hard where
// neither makes it
[[nodiscard]] MTL::ComputePipelineState* NewComputePipeline(MTL::Device* device, const MTL4::ComputePipelineDescriptor* descriptor, std::string_view name);
[[nodiscard]] MTL::RenderPipelineState* NewRenderPipeline(MTL::Device* device, const MTL4::RenderPipelineDescriptor* descriptor, std::string_view name);

// the device's residency set, on each of its queues (Queue's constructor):
// what the gpu reads and writes through the argument buffers resident by it, no per draw or dispatch useResource (Metal
// 4 has none). standalone buffers and textures, heaps and acceleration structures join as they are made and leave as
// they are released (MakeResident, EndResident: a resource placed in a heap is the heap's), and the set is committed
// before a submit's command buffers when that changed it (CommitResidency, Queue::Submit). what a command binds
// directly (a copy's staging buffer, an argument buffer, the drawable) Metal makes resident itself
void MakeResident(MTL::Device* device, const MTL::Allocation* allocation);
void EndResident(MTL::Device* device, const MTL::Allocation* allocation) noexcept;
void CommitResidency(MTL::Device* device);
[[nodiscard]] MTL::ResidencySet* ResidencySetOf(MTL::Device* device);

// whether the application asks for ray queries: unless SPEEDO_RAY_QUERY=0, as Vulkan's backend's (rhi::vk::RayQueriesEnabled;
// whether the shaders use them is the scene's choice, the BVHs by default on macOS: Apple's gpu restarts with ray tracing)
[[nodiscard]] bool RayQueriesEnabled();

// a memory block's allocation: a placement heap, resources placed at offsets in it (see MemoryBlock)
struct AllocationObject
{
	MTL::Heap* heap = nullptr; // retained
};

// a fence: a shared event and the value it waits for
struct FenceObject
{
	MTL::SharedEvent* event = nullptr; // retained
	uint64_t value = 0;
};

// a shader module: its entry point's library, compiled by Metal's runtime compiler asynchronously from the module's
// creation (a layout's dozens of entry points compile in parallel, on Metal's threads), waited for by the first pipeline
// made of it, where the pipelines are made (the executor's tasks). compiled at the layout's creation, on the draw thread
// (Scene's first frames), a layout's libraries held the draw thread one after another: past the client's 20 s hang
// check in the quick tier's first batch of clients (3 of 61 lost, twice)
struct ShaderModuleObject
{
	std::string name; // the entry point's
	std::atomic<bool> done{false}; // the compile's ended (library or error set)
	MTL::Library* library = nullptr; // retained, once done (none where the compile failed)
	std::string error; // the compile's, where it failed

	// waits for the compile (Metal's, not a task's), failing hard where it failed
	[[nodiscard]] MTL::Library* Library();
};

// a render target's draws of its own: its clears of a rect inside its pass (RenderTarget::ClearRect: Metal clears no part
// of an attachment, so a triangle drawn over the rect, writing the clear value to the attachment alone, its depth and
// stencil for a depth stencil one) and its scaled blits (RenderTarget::Blit: a pass of its own on the destination, a
// triangle over it sampling the source). the library at the first, a pipeline per attachment at its first (rendertarget.cpp)
struct RenderTargetClearObject
{
	std::mutex mutex; // the first clears' and blits' (a target's passes may record on several threads)
	MTL::Library* library = nullptr; // retained
	std::vector<MTL::RenderPipelineState*> pipelines; // the clears', by attachment (retained, null until its first clear)
	std::vector<MTL::RenderPipelineState*> blitPipelines; // by destination attachment (retained, null until its first blit)
	MTL::SamplerState* nearest = nullptr; // a blit's filters (retained, clamped to the source's edge)
	MTL::SamplerState* linear = nullptr;
	MTL::DepthStencilState* keep = nullptr; // a color clear's: depth and stencil kept (retained)
	MTL::DepthStencilState* write = nullptr; // a depth clear's: depth written (retained)
	MTL::DepthStencilState* writeStencil = nullptr; // a depth stencil clear's: depth written, the stencil replaced (retained)

	RenderTargetClearObject() noexcept = default;
	RenderTargetClearObject(const RenderTargetClearObject&) = delete;
	RenderTargetClearObject& operator=(const RenderTargetClearObject&) = delete;
	~RenderTargetClearObject();
};

[[nodiscard]] inline MTL::Device* ToMetal(MTL::Device* device) noexcept { return device; }

} // namespace rhi::metal
