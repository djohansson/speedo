# Backends plan: Metal, then D3D12

speedo's renderer (gfx and the client) talks to the graphics api only through rhi, which is templated on a `GraphicsApi` and speaks its own vocabulary (`rhi/vocabulary.h`). This plan covers the second and third backends beside Vulkan's: Metal (macOS) and D3D12 (Windows). Both work: the client runs on each, headless and windowed, with ray queries, timestamps and crash reports. gfx and the client are compiled once per api in inline namespaces, and the api is chosen at run time by `SPEEDO_GRAPHICS_API` (Vulkan by default on Windows and Linux, Metal on macOS). The shaders are slang, compiled to SPIR-V, MSL and DXIL. Remaining: a few Metal leftovers (step 10) and D3D12's WARP gaps (step 7).

## Contents

- [The shaders on slang's Metal and HLSL targets](#the-shaders-on-slangs-metal-and-hlsl-targets)
- [What rhi asks of a backend](#what-rhi-asks-of-a-backend)
- [Exceptions, by "portable by default"](#exceptions-by-portable-by-default)
- [Metal](#metal)
- [D3D12](#d3d12)
- [The plan (Metal)](#the-plan-metal)
- [Metal 4](#metal-4)
- [The plan (D3D12)](#the-plan-d3d12)
- [Async compute](#async-compute)

## The shaders on slang's Metal and HLSL targets

Every entry point of every layout the client loads compiles to MSL and to DXIL. `scripts/shadercheck.ps1 -Target metal|hlsl|dxil -Validate` checks them (the MSL through Metal's runtime compiler, `src/tools/macos/mslcheck.mm`; the DXIL through DXC), each entry point compiled alone.

- **Parameter blocks.** The shaders declare one `ParameterBlock<T>` per descriptor set (`bindings.slang`): a descriptor set on Vulkan, an argument buffer on Metal, a descriptor table in its own register space on D3D12 (`-parameter-blocks-use-register-spaces`). Fields keep their old names, so gfx still binds by name (`Pipeline::SetDescriptorData`). Slang ignores `[[vk::binding]]` inside a block (fields bind in declaration order), so declaration order is the binding order.
- **Buffer layout.** Slang lays out Metal's buffers packed, Vulkan's as std430. Structs that buffers hold pad explicitly in `capi.h`, and the shader compiler fails any compile where a buffer's layout is not std430 (`CheckPackedLayout`).
- **Slots and registers.** The shader compiler reads each target's own numbering (`AssignSlots` for Metal buffer indices, `AssignRegisters` for DXIL registers) because slang numbers per declaration order or per register class, not by set or binding.
- **Portable shader fixes.** `WavePrefixSum(1u)` replaces `WavePrefixCountBits(true)` (missing from slang's Metal target); every field of `VertexOutput` has a semantic (works around a slang crash on nested structs in Metal vertex outputs).
- **Specialization constant** (`kSkippedLayers`, `[vk::constant_id(0)]`): a Metal function constant; on D3D12 compiled per value (see D3D12).
- **Ray queries** come out as `metal::raytracing` intersection queries and as DXR 1.1 inline queries.

## What rhi asks of a backend

rhi's public headers are in its own vocabulary, and its class templates are generic in the backend `G`. `BackendTypes<G>` (`rhi/types.h`, one `types.inl` per backend) names the backend's types: gfx and the client use only handles, `DescriptorType` and `Flags`; the rest are the backend's structs kept as members. A backend instantiates the templates in `rhi/<backend>/instantiate.cpp`. The second backend proved the abstraction: generic code was cleared of Vulkan structs, and Device, Queue, Pipeline and the descriptor classes' shared halves moved into rhi's generic headers.

What the renderer needs, which a backend provides or has a named exception for: dynamic rendering, timeline semaphores, push descriptors and constants (at most 128 bytes), one specialization constant, descriptor sets (8 sets, 1024 non-uniformly indexed textures, 64 samplers), indirect draws with a count, dispatch indirect, buffer addresses, acceleration structures and ray queries (optional), timestamps, graphics and async compute queues, secondary command buffers, a swapchain with present wait, a pipeline cache, and crash reports with breadcrumbs.

`src/tools/rhitest.cpp` (kernels `rhitest*.slang`) tests rhi generic in the backend: compute, images, the environment kernels, draws, indirect draws and blits, compared against Vulkan.

## Exceptions, by "portable by default"

Each is named in rhi for what the platform lacks, as `drawIndirectCountEmulated` is. Metal has no indirect draws with a count, timestamps only at encoder boundaries, no secondary command buffers (inline encoding instead) and its own acceleration structure instance layout. D3D12 has no specialization constants and no push descriptors for images. None blocks: no feature the renderer needs is missing on either.

## Metal

Sources: `rhi/metal`, using metal-cpp (Apple's header-only C++ wrapper, overlay port `ports/metal-cpp`), so the project stays C and C++. The device requires Metal 4 (`MTLGPUFamilyMetal4`), and where it is missing (a virtual machine's paravirtual gpu, CI's macOS runner's: docs/notes/build.md, "CI") tells the user and ends the process (docs/notes/rhi.md, "A device that can't run a backend").

| rhi | Metal |
| --- | --- |
| queues, timelines | one `MTL4CommandQueue` per queue type (graphics, compute, transfer), each with its own timeline and gpu profiler; timelines are `MTLSharedEvent`s, which the queue waits for and signals itself; a submission's command buffers committed together, the commit's feedback marking their completions and reporting a failure |
| command buffers | `MTL4CommandBuffer`s, each recorded into an `MTL4CommandAllocator` of its own, both the pool's and reused once the command buffer's completion says its commands are done (a pool is reset while the gpu may still run them); the handle also holds the current encoder, ended and begun as the commands' kind changes, each beginning after its queue's work (`barrierAfterQueueStages`) |
| secondary command buffers | recorded inline into the primary's render encoder |
| barriers, layouts | untracked resources: a barrier is the open encoder's `barrierAfterEncoderStages`, and each encoder begins after its queue's work; layouts and ownership transfers are no-ops |
| descriptor sets | tier 2 argument buffers: 8 byte fields in declaration order, 16 sets in one shared buffer, bound at the slot the shader compiler reads from the MSL layout; what they reference resident by the device's residency set (see residency), bound by address through the encoders' `MTL4ArgumentTable`s (a compute one, a vertex and a fragment one); pushed sets uploaded |
| push constants | uploaded into the command pool's upload chunks (Metal 4 has no `setBytes`) and bound by address, padded to a multiple of 16 bytes |
| specialization constants | function constants |
| shaders | MSL, one library per entry point, compiled asynchronously at run time (the first pipeline waits for its library) and precompiled for installs; relaxed math |
| render passes | a render pass descriptor and the command buffer's render encoder; rects cleared inside a pass and scaled blits are draws (Metal clears no part of an attachment and its blit scales nothing) |
| indirect draws with a count | none: the existing exception (`DeviceLimits::drawIndirectCountEmulated`) |
| clip space | rhi's is Vulkan's (y down); the backend flips the viewport |
| acceleration structures | `MTLAccelerationStructure`s built on the compute encoder from Metal 4 descriptors of address ranges; rhi's 64 byte instances converted by a kernel into Metal's layout just before each top level build; buffers registered by address (`metal::FindBuffer`) for a range's length |
| timestamps | an `MTL4CounterHeap` per query pool, written precisely in the open encoder (or where the next one begins), ticks converted to nanoseconds |
| swapchain | a `CAMetalLayer` set on glfw's view (`PlatformCreateMetalLayer`); the swapchain's own images are copied into each drawable at present, the queue waiting for the drawable and signalling it; present wait from the drawable's presented handler |
| crash reports | a commit's feedback error, with the command buffers' labels and the passes they recorded (Metal 4 names no encoder); breadcrumbs as encoder labels and debug groups; no fault addresses |
| validation | `MTL_DEBUG_LAYER` (set by `-Validate`), `MTL_SHADER_VALIDATION` by hand |

Notes:

- Ray queries are opt in on macOS because Apple's gpu restarts under Metal ray tracing beside other gpu work (`SPEEDO_RAY_QUERY=1`; see docs/notes/indirect-lighting.md). The ray query switch is made while running, with the scene choosing the shader variant.
- Formats Metal lacks fail hard (24 bit color, depth 24 stencil 8), as do texel buffers, inline uniform blocks, dynamic offsets and combined image samplers until something needs them.
- The graphics api is chosen at run time in one binary (see the overview); docs/notes/build.md has the build's side.

## D3D12

Sources: `rhi/d3d12`, built on Windows. Dependencies: `directx-headers`, `directx-dxc`, `d3d12-memory-allocator`. The device requires shader model 6.8, enhanced barriers and resource binding tier 3, and tells the user what is missing (docs/notes/rhi.md, "A device that can't run a backend").

| rhi | D3D12 |
| --- | --- |
| queues, timelines | direct and compute queues, `ID3D12Fence` timelines; one queue per family |
| command buffers | a command allocator and list each; a pool waits for its lists before resetting its allocators; secondary command buffers record into the primary's list |
| barriers, layouts | enhanced barriers; an image's D3D12 layout follows from rhi's and the list's type, untracked (`d3d12::ImageLayoutOf`); Vulkan's general layout is the queue's common layout, which another queue type can't use or leave: an image in it moves between the direct and compute queues by a hand-off through the common layout (`DeviceLimits::generalLayoutShared`, `CommandEncoder::ReleaseOwnership`, `AcquireOwnership`); compute lists take no render target or depth layout, nor clears |
| descriptor sets | ranges of the device's shader visible CBV/SRV/UAV and sampler heaps, one root descriptor table per set; sampler tables are shared by content |
| push constants | root constants at an explicit register (`b0`) |
| specialization constants | none: each value compiled as its own binary, linked per value (`SHADER_SPECIALIZATION_CONSTANT_LINKED`), the backend's pipeline taking its variant's binary |
| shaders | DXIL from slang through DXC at shader model 6.8; `SHADER_TARGET_NO_POINT_SIZE` and `SHADER_TARGET_CLIP_Y_UP` defined for it |
| render passes | render targets' views set at `Begin`; rect clears are `ClearRenderTargetView`'s; scaled blits (and mip generation) are draws with HLSL compiled by `d3dcompiler_47` |
| indirect draws | `ExecuteIndirect` with a count buffer, so no exception; indirect commands stay Vulkan's layout (6.8's `SV_StartInstanceLocation`) |
| pipeline state | a state per cull mode and front face, made at first draw (D3D12 keeps them in the pipeline state); cache is an `ID3D12PipelineLibrary1` (`pipeline.d3d12.cache`) |
| clip space | flipped in the vertex stage (`ClipSpace`, `gfx/shaders/clip.h`), since D3D12's viewport cannot flip |
| acceleration structures | DXR 1.1 inline ray queries; rhi's instances are already D3D12's layout |
| timestamps | query heaps resolved into readback buffers; direct and compute queues profiled |
| swapchain | DXGI flip model on the window's HWND; own images copied into DXGI's buffers at present (they take no unordered access); fifo, mailbox and immediate (tearing where allowed); present wait on a swapchain fence; alt+enter left to the application |
| crash reports | DRED breadcrumbs and page faults, on unless `SPEEDO_D3D12_DRED=0`; the frame graph's passes as markers the gpu writes into a ring per queue type (`WriteBufferImmediate`), which DRED's contexts don't name |
| validation | debug layer (`SPEEDO_D3D12_VALIDATION`, set by `-Validate`), GPU based validation (`SPEEDO_D3D12_GPU_VALIDATION`) |
| memory | D3D12MA; host visible buffers the shaders read use the GPU upload heap where the system has it, staging and readback buffers stay in system memory |
| headless, CI | WARP (`SPEEDO_D3D12_WARP`) |

Notes:

- Barriers from and to the common layout wait for all of the list's work, and a global barrier's sync and access must suit the list's queue type.
- **WARP from Microsoft's NuGet package.** Windows' WARP crashes in the client with ray queries; the NuGet package's WARP (`scripts/fetch-warp.ps1`, testing only, never shipped) runs the client but fails on a bug that the shader compiler works around by passing DXC `-opt-disable sink -opt-disable gvn` (`gfx::shadercompiler::kDxcOptions`).
- Vulkan is the default on Windows; D3D12 is chosen by `SPEEDO_GRAPHICS_API=d3d12`, and the quick tier runs both.

## The plan (Metal)

1. Done: portable shader fixes (`WavePrefixSum`, semantics on `VertexOutput`), checked on Vulkan.
2. Done: a parameter block per descriptor set in every layout; all entry points pass Metal's compiler and the HLSL check.
3. Done: the backend beside Vulkan (`kMetal`, `BackendTypes<kMetal>`, `ports/metal-cpp`) and rhitest's first dispatch.
4. Done: device, queues, timelines, buffers, images, shaders, compute pipelines and argument buffers; the environment kernels match Vulkan's.
5. Done: render pipelines and passes, draws, indirect draws (issued per command from the host), rect clears.
6. Done: the swapchain, present modes, the ImGui renderer.
7. Done: acceleration structures and ray queries (opt in), timestamps and crash reports. Residency sets remain open (see step 10).
8. Done: the quick tier and the visual checks on Metal; frame times against KosmicKrisp (Metal faster).
9. Done: both backends in one binary, chosen at run time; gfx and the client compiled once per api in inline namespaces (`gfx::vk`, `gfx::metal`), with header-only libraries' implementations in `gfx/libraries.cpp`.
10. Leftovers. Done: crash breadcrumbs and reports, present wait, scaled blits, asynchronous shader library compiles, dedicated compute and transfer queues, `-Validate` on Metal (api validation), installs' MSL precompiled by `shaderprecompile`. Residency sets, the pipeline cache and Metal 4's queues and barriers: the Metal 4 steps below. Open: indirect command buffers (indirect draws and a count issued from the gpu in one call; deferred, Metal 4 step 7); Metal's shader validation in `-Validate`.

## Metal 4

The backend moves from Metal 3's command queues to Metal 4's (the user's call), so that it uses the hardware as Metal now means it to be used: explicit residency and barriers, argument tables, the asynchronous compiler, and binary archives built when an install is packaged. metal-cpp (27.0.1, `ports/metal-cpp`) wraps all of it (`MTL4*.hpp`).

| rhi | Metal 3 now | Metal 4 |
| --- | --- | --- |
| queues, timelines | `MTLCommandQueue`; a submit's waits and signals encoded in command buffers of their own | `MTL4CommandQueue`, which waits on and signals `MTLSharedEvent`s itself (`wait`, `signalEvent`), and commits several command buffers at once |
| command buffers | one-shot from the queue | `MTL4CommandBuffer`s recorded into an `MTL4CommandAllocator` per frame in flight, reset when the frame's timeline value is reached |
| encoders | render, compute, blit and acceleration structure encoders | render and compute (`MTL4ComputeCommandEncoder` also copies and builds acceleration structures): fewer encoder changes |
| residency | the device's `MTLResidencySet` on the queues (`metal::ResidencySetOf`): standalone buffers and textures, heaps and acceleration structures added when made, removed when released, committed at a submit when it changed | `MTLResidencySet`s on the queue: the allocator's memory added as it is allocated, committed when it changed; no per draw calls |
| barriers | untracked resources: a fence per queue between encoders, and the open encoder's `memoryBarrier` | none tracked: rhi's barriers (which the frame graph places for Vulkan already) become stage barriers (`barrierAfterQueueStages`, `barrierAfterEncoderStages`, within an encoder `barrierAfterStages`) |
| descriptor sets, push constants | argument buffers bound with `setBuffer`; push constants and pushed sets with `setBytes` | `MTL4ArgumentTable`s holding gpu addresses: argument buffers as now; push constants and pushed sets from a per frame upload ring (Metal 4 has no `setBytes`) |
| shaders, pipelines | the device's `MTL4Compiler` (`metal::CompilerOf`): a library per entry point, asynchronous; pipelines from function descriptors (always specialized: a function with function constants fails validation otherwise), made where the executor's task waits | `MTL4Compiler` tasks for libraries and pipelines, which look binary archives up first |
| pipeline cache | none (Metal's own shader cache) | `MTL4Archive`s: a packaging step runs the client over its scenes with an `MTL4PipelineDataSetSerializer` recording every pipeline, serializes them into an archive installed beside the precompiled MSL, which the compiler looks up at run time |
| timestamps | counter samples at encoder boundaries | `MTL4CounterHeap`s of timestamps, written where the passes begin and end |
| swapchain | the drawable presented from the command buffer | the queue waits for the drawable and signals it (`wait`, `signalDrawable`) |

Steps, each measured on the quick tier, visualtest and the benchmark poses' frame times against the step before:

1. Done: explicit barriers on today's queues: resources made without hazard tracking, rhi's barriers mapped to fences and `memoryBarrier`s. What breaks shows where the backend leaned on tracking that the Metal 4 encoders won't do. First, because `useResource` does two things: it makes what an argument buffer references resident, and it is how Metal 3 tracks hazards through argument buffers at all. Nothing broke (visualtest on Metal with api validation), and the frames got slightly faster without the tracking.
2. Done: residency sets on today's queues: what the sets reference made resident by the allocator's residency set (heaps, standalone buffers and textures, acceleration structures; added when made, removed when released after the gpu is done), not `useResource` (the open item of step 10). Measures the cpu's encoding time apart from the rest. The frames' times didn't change (gpu bound); acceleration structures join the set too, untried until ray queries run again.
3. Done: the `MTL4Compiler` for libraries and pipelines, the libraries compiled asynchronously as before; the pipelines are made as before, where the executor's tasks wait (the compiler's asynchronous pipelines left for when the archive comes, step 6).
4. Done, with step 5: the `MTL4CommandQueue`, allocators, command buffers, encoders and argument tables, with the push constants uploaded; Metal 3's queue path replaced. A pool's command buffers and allocators come back to it only once their completion says the gpu is done (the frame loop resets the pool of two frames before, waiting only for the frame its slot last held, four before: reset allocators corrupted a command buffer still running, which timed out).
5. Done, with step 4: timestamps from counter heaps, precise in an encoder (relaxed ones fall at the encoder's boundaries, a pass of its own then 0 ms), between encoders where the next one begins (the command buffer's own, beside the encoders', came out of order). Passes of no work (Exposure Readback, UI Uploads) and Prepass Late (a few microseconds) read in a few frames only.
6. Done: the binary archive as a packaging step: `scripts/package.ps1` runs the build's client once over every glTF research scene at once (fetched for it), headless with its interface, recording every pipeline compiled (`SPEEDO_METAL_ARCHIVE_RECORD`: a pipeline data set serializer on the compiler, binaries alone), and installs `pipelines.mtl4archive` beside the precompiled shaders; a pipeline comes from it where it holds it (`metal::NewComputePipeline`, `NewRenderPipeline`), else is compiled and counted, the misses reported at exit. Binary archives are the gpu family's they were recorded on: another family's pipelines all miss, and compile as before (Apple's `metal-tt` could make an archive of several families from `serializeAsPipelinesScript`'s script). Measured: a cold install (its own Metal caches cleared) ready in the classroom in about 5 s with it, 10 without; what is left is Metal compiling the shipped MSL into libraries.
7. Deferred: indirect command buffers. The host issues an indirect draw's commands one by one, and that costs little: Bistro at its benchmark pose (2560x1440, gpu bound at 70 ms a frame) issued 427 draws a frame (the commands' slots, zeroed past the count) at 92 ns each, 0.04 ms a frame. An indirect command buffer needs a kernel encoding the draws into it (MSL's `command_buffer`, which slang doesn't emit), for less than a tenth of a millisecond saved; revisited when a scene's draws make the cpu's encoding show.

Decided:

- The settings stay as they are through the steps (ray queries opt in on macOS, BVHs by default); the defaults are evaluated once every Metal 4 step is in. Apple's gpu restarts under Metal ray tracing (FB25381275; docs/notes/indirect-lighting.md, "Hardware ray queries") come from a reproduction that dispatches through an `MTL4CommandQueue`, so no Metal 4 step runs ray tracing unattended.
- The backend compiles through the `MTL4Compiler`.
- After the steps, async compute (the user's call): the frame graph putting compute passes that can overlap the frame's raster work on the compute queue, with the waits between the queues' timelines. The backend has three queues already (graphics, compute, transfer: an `MTL4CommandQueue` each from step 4); Apple's gpus expose no copy engine, so their gain is work overlapping, which every backend shares.
- A pipeline missing from the archive compiles at run time, as now: allowed, but a miss to fix in the archive's scenes, so a build reports its misses. A miss that fails or crashes the client is a hard failure.

Checked before step 3: pipelines from the `MTL4Compiler` serve Metal 3's encoders, render pipelines too, though Metal 4's descriptor takes no depth or stencil format (visualtest on Metal with api validation passes, no messages), so step 3 went ahead of step 4.

## The plan (D3D12)

The steps are Metal's, with Metal's design as the model where the apis agree.

1. Done: the shaders as DXIL (`rhi::ShaderFormat::kDxil`); all entry points pass DXC's validation.
2. Done: the backend (`kD3D12`, `rhi/d3d12/instantiate.cpp`) with rhitest's compute and image checks, matching Vulkan.
3. Done: render pipelines and passes, `ExecuteIndirect` with a count, rect clears and scaled blits; rhitest's draws match Vulkan's bit for bit.
4. Done: the client on D3D12 headless (`SPEEDO_GRAPHICS_API=d3d12`, gfx and the client compiled a third time), captures matching Vulkan's at manual exposure.
5. Done: the swapchain, present modes, present wait and the ImGui renderer; the presentation test passes.
6. Done: timestamps, DRED crash reports, acceleration structures and DXR ray queries.
7. Mostly done: the quick tier passes on D3D12 with the debug layer (and runs on each api by default), the visual checks and frame times match Vulkan's at parity. Open: CI on WARP (Windows' WARP crashes with ray queries; the NuGet WARP's visual checks pass except the furnace, whose emitters' light is short on WARP alone, not yet explained), and untried: the pipeline library's gain on a driver without its own cache, DRED on a real fault.

## Async compute

After the Metal 4 steps (the user's call): compute passes that can overlap other work run on the compute queue, beside the graphics queue's. Every backend has the queues already (an `MTL4CommandQueue` each on Metal; a compute family where the device has one on Vulkan; a compute queue on D3D12); what is new is a frame recorded onto two queues.

- The frame graph records each pass onto the queue it is given: the graphics queue, or the compute queue for the passes asked for it (compute passes only: no attachments, no graphics stages). Its uses already say what each pass reads and writes, so the graph knows where the queues must wait for each other.
- A frame records into `gfx::FrameQueues`: the graphics queue's command buffer, which the graph ends and submits where what follows must wait (a timeline wait begins a submission), and the compute queue's. A compute submission begins after the graphics work recorded before it (the graphics command buffer so far submitted: the fork), which also orders it after what the frame submitted before (uploads, the frame before's). A pass that uses what the other queue's open submission wrote, or writes (or moves to another layout) what it uses, ends both queues' submissions there, the next waiting for the other's (the join). The frame's last graphics submission waits for the compute queue's last, so a frame's work is done when its graphics timeline value is, as now.
- Each queue keeps its own barrier state: a timeline wait makes the other queue's writes visible, so a queue's barriers are for its own work. A transient's first use is a write to the other queue (its memory's), and so is a move to another layout where images have layouts (`DeviceLimits::imageLayouts`: on Metal a transition is bookkeeping and a barrier in its own queue's encoder).
- The transients a compute queue pass uses aren't aliased: its work runs while the graphics passes after it do, so the pass order no longer bounds their lifetimes (the shadow trace list shared bytes with the visibility tiles, which made the visibility pass wait for the compute queue).
- The graph reorders the passes where one runs on the compute queue: a topological order of their uses (a pass with side effects pinned) that records a compute queue pass as soon as what it uses is, and the graphics passes that don't wait for it before those that do, so it overlaps every graphics pass that doesn't use its output. Transients are placed by that order. Elsewhere the order is as added.
- The passes on the compute queue are the renderer's (`PassBuilder::AsyncCompute`, from what was measured), which `SPEEDO_ASYNC_COMPUTE=<pass>[;...]` replaces to measure others (`scripts/asynccompute.ps1` runs a list of sets against the default: performance-plan.md).
- A backend runs the compute queue beside the graphics queue where its device was made for it (`RHIInitializationData::asyncCompute`, which the client sets where passes go on it: gfx's `framegraph::AsyncWanted`) and `DeviceLimits::asyncCompute` says so, else everything is recorded on the graphics queue, as before.

Steps:

1. Done: the mechanism, on Metal (`DeviceLimits::asyncCompute`), off unless passes are named: Metal's resources are untracked and shared by its queues, with no layouts. D3D12's and Vulkan's say no until their step: D3D12's compute queue takes no render target or depth layouts (the graph would make the transitions of what goes to the compute queue on the graphics queue), and Vulkan's resources are exclusive to one queue family (concurrent sharing between the graphics and compute families, as the swapchain's images have where the compute queue presents, or ownership transfers). Measured on Metal (2560x1440 balanced, two runs each, interleaved), the GI pass on the compute queue: classroom 17.78/17.79 to 17.19/17.13 ms a frame, Sponza at its benchmark pose 20.35/20.39 to 19.79/19.79, living-room 30.17/30.21 to 29.62/29.73, kitchen 25.77/25.86 to 25.69/25.70, bathroom 26.49/26.49 to 26.43/26.47 (Bistro's runs spread more than any change). More on it gave less in the classroom: with the traced shadows' passes as well 17.49/17.48, the GI near field's as well 17.71/17.70, the reflections' as well 17.80/17.82 (each chain's consumer is declared right after it).
2. Done: the default set, from those measurements: the GI pass (`PassBuilder::AsyncCompute`), which `SPEEDO_ASYNC_COMPUTE` replaces where set (empty for none). Bistro at its benchmark pose (2560x1440, three runs each, interleaved): 65.91/65.84/65.97 to 63.72/63.51/63.77 ms a frame. The other chains (the traced shadows', the near field's, the reflections') gave less, each one's consumer declared right after it (step 3).
3. Done: the graph reorders the passes where one runs on the compute queue (the user's call, for the platforms that gain more from it than Metal: general, whatever the gain here). A list schedule over the passes' declared dependencies; transients placed by the order; passes with side effects pinned. What it could give, by the declared dependencies and the classroom's pass times (2560x1440 balanced, one queue): the passes summed 17.9 ms, the critical path 15.7 (through the GI pass, the near field, the visibility pass, the reflections, the composite and the upscaling); Bistro's critical path 69.3 against a 73.7 ms frame. Measured on Metal (interleaved, two runs each, reordered against SPEEDO_REORDER_PASSES=0): with the GI pass alone on the compute queue, classroom 17.21/17.50 against 17.22/17.22 ms, Sponza 19.96/19.99 against 20.00/19.97, living-room 30.00/30.01 against 29.95/30.02; with the chains as well, in the classroom, the traced shadows' 17.58/17.47 against 17.60/17.48, the near field's too 17.72/17.73 against 18.08/17.70, the shadows' and the near field's without the GI pass 17.77/17.79 against 17.84/17.84, the reflections' with the GI pass 17.28/17.25 against 17.28/17.30: on Metal no gain beyond the GI pass's overlap. The captures with every chain on the compute queue, reordered against not, within two runs' spread of each other (Metal api validation): classroom 0.0115 against 0.0117 stops mean |log2| luminance, kitchen 0.0121 against 0.0119, Bistro 0.0057 against 0.0049.
4. D3D12, then Vulkan (the user's order), in four steps:
   1. Done: the graph, for every backend whose images have layouts. Attachment and present layouts are the graphics queue's: a D3D12 compute list takes no render target or depth layout, and a Vulkan compute family has no attachment stages. So at a fork the graphics queue moves the images that the compute submission's passes use out of those layouts, into the layout each pass uses. Execute lays out the frame's submissions before it records (the forks and joins as recording decides them), so that a fork knows its submission's compute passes. Where the queues share no general layout (`DeviceLimits::generalLayoutShared`, D3D12's exception), an image in the general layout that moves to the other queue is released by the queue holding it and acquired by the other (rhi's `ReleaseOwnership`, `AcquireOwnership`). The hand-off counts as a write for the waits, and happens only at submission boundaries, where D3D12's lists end and finish and flush their work anyway, so the common layout's full wait adds nothing. Checked with the D3D12 debug layer and the Vulkan validation layer's core and synchronization checks: the classroom, 300 frames with the GI pass and each chain on the compute queue, no message.
   2. Done: D3D12: `asyncCompute`, with the exception. Its general layout is a queue's own common layout (`DIRECT_QUEUE_COMMON`, `COMPUTE_QUEUE_COMMON`): storage images are sampled in it, and no layout that both queues take allows both. A hand-off goes through `COMMON`. Compute lists fail hard on attachment and present layouts and on image clears, and the compute queue's timestamp frequency is checked against the direct queue's. rhitest: an image in the general layout written on the compute queue, read on the graphics queue, and back. Checked with the debug layer, and with gpu based validation's state tracking (`SPEEDO_D3D12_GPU_VALIDATION=state`: the full one's patched shaders draw too slowly) with the GI pass on the compute queue: no message. NVIDIA's driver loses the device where a kernel holding more than about 5.4 KB of local memory a thread runs on one queue while the other has work, which the software ray queries' kernels do (a traversal stack for each inlined call: 8 KB in the reflections' and the GI resolve's). So `DeviceLimits::asyncLargeLocalMemory`, false on D3D12: a frame whose shaders traverse the BVHs stays on the graphics queue (the user's call). Measured instead: one stack a kernel, a `static` array, which HLSL zero-initializes at every thread's start (D3D12's frames with software ray queries up to twice as long: Sponza 7.8/9.8 to 15.8/17.1 ms), and stackless traversals of the moving BVH by parent links, plain, with a trail of bits a level, and with a short stack in registers (Vulkan's BrainStem frame 16 to 26% longer).
   3. Done: Vulkan: resources concurrent across the device's distinct families (graphics, compute, transfer) where it runs async compute (the user's call), as the swapchain's images are where another family presents, and only there (the user's call): concurrent, Bistro's frame with nothing on the compute queue took 22.0 against 21.6 ms (the other scenes within 0.03 ms). The compute queue's passes read what the graph doesn't track (geometry, the BVH, instances, textures, the environment), which ownership transfers would need declared; the uploads' transfers are skipped for concurrent resources. Barriers' stages are filtered by the command buffer's family (a compute family has no graphics stages), as D3D12's are by its list's type. KosmicKrisp keeps its one queue. Checked with the validation layer's core and synchronization checks.
   4. Done: measured on Windows (an RTX 4070 Ti SUPER, driver 610.88; 2560x1440 balanced, hardware ray queries, two runs each, interleaved), the frame with nothing on the compute queue against the GI pass on it: on D3D12 classroom 6.75/6.73 against 6.77/6.78 ms, living-room 8.30/8.45 against 8.39/8.36, kitchen 8.08/7.99 against 8.58/8.13, bathroom 8.61/8.63 against 8.65/8.73, Sponza 7.48/6.84 against 7.29/7.63, Bistro 20.22/20.24 against 20.19/20.13; on Vulkan 6.51/6.43 against 6.64/6.66, 8.86/8.81 against 9.12/8.91, 8.50/8.35 against 8.64/8.74, 9.44/9.46 against 9.80/9.81, 6.52/6.33 against 6.49/6.75, 18.55/18.58 against 19.38/19.20. The chains on it as well gave nothing more on D3D12 and less on Vulkan (bathroom 10.06/10.05 with the near field's, 10.06/10.07 with the reflections'; Bistro 19.71/19.68 and 19.73/19.75), and without the reorder the frames were within the runs' spread. So the default set differs by platform (the user's call): the GI pass on Metal, where it gains; none on D3D12 and Vulkan, whose devices run no compute queue beside the graphics queue unless `SPEEDO_ASYNC_COMPUTE` names passes.
5. Done: the default set on Metal measured again (the GI pass's cost had changed since, and the queues take submits from any thread): the GI pass and the traced shadows' chain (`Shadow Classify`, `Shadow Trace`, `Shadow Denoise X`, `Shadow Denoise Y`; the user's call). `scripts/asynccompute.ps1` (performance-plan.md), headless at 2560x1440 on Metal through the BVHs, 1200 frames, two rounds, at the Bistro pose of the 30 Hz measurements and Sponza's benchmark pose. The GI pass alone no longer gains: 33.978 against 33.940 ms with nothing on the compute queue at Bistro, 15.156 against 15.133 at Sponza. With one chain beside it: the shadows' 32.306 and 14.917 (a second run of the sets: 32.474 against the GI pass alone at 34.029, and 14.895 against 15.127), the near field's 32.826 and 14.617, the emitters' 33.400 at Bistro. More gives the gain back: the four chains beside the GI pass 33.968 and 15.226, all the script's chains (the sky's and the post passes too) 33.843 and 15.341, the shadows' and the near field's together 33.737 and 15.145. The shadows' chain without the GI pass 33.111 and 14.928. So what gains is the two queues' work evened out, and where they wait for each other, not how much the compute queue holds; the best set differs by scene (Sponza's is the near field's chain), which a graph that picks the set from the passes' times and dependencies would follow. Vulkan and D3D12 as before, until measured with the script on Windows.
