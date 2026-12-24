# rhi

rhi (src/rhi) is the graphics backend abstraction, templated on `GraphicsApi` (Vulkan 1.4, Metal, D3D12). This note covers the abstraction's model, mostly as the Vulkan backend has it: how objects are built, moved, identified and tracked; how frames, command buffers, queues and descriptor sets are owned and shared; how pipelines keep their layouts and caches; what a crash or hang leaves behind; then Vulkan specifics and the C++ gotchas a developer must respect. The Metal and D3D12 backends are described in docs/backends-plan.md.

## Contents

- [The backends](#the-backends)
- [rhi: `Object<T>` / `DeviceObject<T>` base classes](#rhi-objectt--deviceobjectt-base-classes)
- [Move-via-Swap idiom](#move-via-swap-idiom)
- [rhi object identity and tracking](#rhi-object-identity-and-tracking)
- [Frame indices are slots, not swapchain images](#frame-indices-are-slots-not-swapchain-images)
- [Command buffers: one owner each](#command-buffers-one-owner-each)
- [Queues: one per queue type, any thread's](#queues-one-per-queue-type-any-threads)
- [Descriptor sets: redundant updates consume the pool](#descriptor-sets-redundant-updates-consume-the-pool)
- [Pipelines own their layouts, by name](#pipelines-own-their-layouts-by-name)
- [Pipeline caches: kept in check](#pipeline-caches-kept-in-check)
- [`rhitest`: rhi checked against Vulkan](#rhitest-rhi-checked-against-vulkan)
- [A device that can't run a backend](#a-device-that-cant-run-a-backend)
- [Crash reports](#crash-reports)
- [Vulkan 1.4](#vulkan-14)
- [Formats the device picks](#formats-the-device-picks)
- [Gotcha: explicit specialization ordering](#gotcha-explicit-specialization-ordering)
- [Gotcha: delegating constructors run their arguments before the base exists](#gotcha-delegating-constructors-run-their-arguments-before-the-base-exists)

## The backends

`rhi` is generic in the backend `G` (`GraphicsApi`): its public headers use `rhi/vocabulary.h`, `BackendTypes<G>` (`rhi/types.h`, one `types.inl` per backend) names the backend's types, and each backend instantiates the templates in `rhi/<backend>/instantiate.cpp` (`rhi/vulkan`, `rhi/metal`, `rhi/d3d12`). All three are linked into one client, and which one runs is chosen at start (layering.md, "client"). What a backend provides and how Metal and D3D12 map rhi's objects: docs/backends-plan.md.

## rhi: `Object<T>` / `DeviceObject<T>` base classes

Most rhi types (`Buffer`, `Fence`, `Queue`, `Pipeline`, ...) derive from `Object<DerivedType>` or `DeviceObject<DerivedType>` (`src/rhi/object.h`, `deviceobject.h`), a CRTP base. `GetInstance()` and `GetDevice()` have no generic definition; each concrete type specializes them with macros, once, in its own `.cpp` (which needs `#include <rhi/rhi.h>`):

```cpp
IMPLEMENT_OBJECT_GETINSTANCE(Foo<kVk>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(Foo<kVk>);   // only if Foo derives from DeviceObject
```

A missing invocation shows as a linker error such as `undefined symbol: rhi::Object<rhi::Foo<...>>::GetInstance() const`.

## Move-via-Swap idiom

Movable types (for example `Device` in `RHI::myDevices`) use `Swap` instead of defaulted moves:

```cpp
void Foo::Swap(Foo& other) noexcept { SuperType::Swap(other); std::swap(myX, other.myX); ... }
Foo::Foo(Foo&& other) noexcept { Swap(other); }          // default-constructs *this*, then swaps
Foo& Foo::operator=(Foo&& other) noexcept { Swap(other); return *this; }
```

A moved-from object holds the default-constructed state, so destructors must guard on `IsValid()` (true iff `GetDesc().uuid` is set) before releasing gpu handles. Not everything is movable: `Instance` deletes its move constructor.

## rhi object identity and tracking

- `ObjectCreateDesc::uuid` identifies a live object; `name` is for debugging. Build descs with the `Create*ObjectCreateDesc(name)` helpers. Validation builds `ENSUREF` that the uuid is non-nil and not held by another live object (`gLiveObjectUuids`), so copying a live object's desc traps.
- `Device` owns no objects but its queues and pipeline: whoever makes an object holds it (the scene its buffers, images and samplers as typed members), and the device outlives them all.
- Every Vulkan object is tracked in validation builds by type and handle (the Statistics window shows them, `GetObjectCounts`). Call `Track(device, type, handle, name)` right after creating a handle and `Untrack(type, handle)` right before destroying it; untracking an untracked handle traps. Handles must be non-null and names non-empty (`GetDebugName(desc)`). Instance level objects use `TrackInstance`.
- Buffers, images, views, framebuffers and render passes are tracked by the `Create*` helpers in `rhi/vulkan/utils.h`: destroy them with the matching `Destroy*` helpers, not `vmaDestroy*`/`vkDestroy*`.

## Frame indices are slots, not swapchain images

A frame's index (`FrameInputs::frameIndex`, `PushConstants::frameIndex`, every per frame buffer and descriptor slot) is its slot of `SHADER_TYPES_FRAME_COUNT`, taken in turn (`Draw`'s `myFrameSlot`). `Draw` waits for the graphics timeline value the last frame that read the slot signaled (`myFrameSlotTimelines`) before anything writes the slot's buffers: the next slot's frame, three frames back, since a frame reads the slot before its own too, for where what moves was a frame ago (`vertex.slang`'s `previousPosition`).

- The swapchain image index (`Swapchain::Flip`) is the output index (`FrameInputs::outputIndex`), used only for what belongs to the image: ComputeMain's and the UI blur's storage views (`gRWTextures` slots below `SHADER_TYPES_OUTPUT_IMAGE_COUNT`), the UI render target and the capture.
- Reason: fifo hands images out in turn, but mailbox and immediate do not, so a frame still on the gpu read buffers the next frame wrote over.
- The slot's wait is the cpu's only wait for the gpu's frames: one fewer frames can be in flight than there are slots. Waiting for the slot's own last frame alone, a frame the gpu had yet to draw read as its last frame's what the frame three on had written, and what moves had motion vectors three frames ahead and the wrong way wherever the gpu held the frames back. Nothing else holds a frame back: a submit returns no fence, and the command pools are reused by the timeline ("Command buffers").
- Test state kept from frame to frame under mailbox too, since unthrottled frames reach states fifo's do not.

## Command buffers: one owner each

A `rhi::CommandBuffer` (`rhi/command.h`) is move-only with a single owner. Code that records into it borrows its handle (`CommandBufferHandle`); only the owner can end it and hand it on, to `Queue::Submit(syncInfo, std::move(cmd))`, or, for a secondary buffer, to `CommandEncoder::ExecuteCommands(std::move(secondaries))`. Both end it if still recording and return it to its pool (`CommandBuffer::Release`).

- `Queue::Submit` sends the commands at once with `syncInfo`'s waits, signals and callbacks, signals the queue's timeline (`GetSemaphore`) with its next value and returns that value: what waits for the work waits for it. `AfterSubmitted()` is the wait for all the queue's work submitted so far (`GetSubmittedValue`).
- A pool (`CommandPool`) is leased from its queue (`Queue::AcquirePool`, a `CommandPoolLease`): the holder's alone while the lease lasts, handing out buffers (`Begin`, `BeginSecondary`, `Allocate`), and handed back as the lease goes, which traps if a buffer is still held. The queue hands a pool out again, reset, once its timeline has reached the value submitted last when the pool came back, and makes a new one where none is that far: there are as many as were ever in use at once (a frame's until the gpu is done with the frame, a load's until its upload ran). A buffer dropped unsubmitted is ended and returned unrun, with a warning in validation builds.
- Who records for a queue takes a `QueueRecorder` (the queue and a leased pool): the frame's (`Draw` leases a pool per frame, which the draw calls and the frame's updates share), a load's own.
- The frame's buffer is `Draw`'s, lent to the scenes, renderer and ui. Uploads and transitions (`UpdateBufferOnGraphics`, `TransitionThenBind`, loader copies) begin buffers of their own. A helper must never end the frame's buffer: that once left the frame recording into an ended buffer.
- A pool's buffers must not be recorded on several threads at once: each thread that records leases a pool of its own.
- An image tracks the layout it is in (its desc's), and so does a render target's attachment (`GetLayout`). `Transition(cmd, layout)` moves it from there, which is right only where commands are recorded in the order they run in. What records otherwise (gfx's frame graph, rendering.md, "Planned, then recorded") tracks ahead of its recording: `SetLayout` says where the image is once everything decided so far has run, with no commands, and the commands take their layouts as arguments and track nothing: `TransitionFrom(barriers, from, to)` (a move added to a `rhi::BarrierBatch`, which `CommandEncoder::Barrier` records with the batch's memory barrier as one command: NVIDIA's Vulkan driver waits for idle at each barrier command; D3D12's step of a discard through an attachment layout is recorded at once), `Image::Clear(cmd, value, layout)`, `GenerateMips(cmd, layout)` (or of a list of images, a level of all at a time, with one barrier a level), the image hand-offs' `ReleaseOwnership` and `AcquireOwnership(image, layout, ...)`. A render target begins with each attachment in its attachment layout, the caller's to see to, and neither `Begin` nor `End` reads or tracks one. So a queue's command buffers may be recorded at once, in another order than they run in, on every backend.
- D3D12's layouts follow from rhi's and the list's type alone (`d3d12::ImageLayoutOf`), nothing tracked in the image object: rhi's general layout is the list's queue's own common layout (a shader resource's for an image without storage usage), a copy list's every layout the common layout. So an image another queue left in its general layout, or a copy queue in its common one, moves only by a hand-off, which takes it through the common layout in the layout it is given (`ReleaseOwnership`, `AcquireOwnership(image, layout, srcFamily, ...)`: the uploads' acquires take the copy queue's images into their layout). A transition from the undefined layout waits for all of its list's work before, as Vulkan's waits for all commands: what used the image last isn't known. The present's copy takes the frame's image from the present layout and leaves it there.

## Queues: one per queue type, any thread's

A queue type (graphics, compute, transfer) has one `rhi::Queue` (`Device::GetQueue(type)`): the backend's queue, the timeline its submits signal, the timeline's callbacks, its gpu scopes and its command pools. When a Vulkan device has no dedicated compute or transfer family (for example KosmicKrisp), those queue types have the graphics queue's: compare addresses to tell whether two types' queues are apart (`Draw`'s async compute, the frame graph's schedule).

- A queue is any thread's and locks for itself (a mutex of its own): a submit takes the timeline's next value and sends its commands under it, so the values are submitted in order, and a present and `WaitIdle` hold it too. Nothing holds it across a frame: the loaders submit their uploads between a frame's submits, also where the transfer queue type has the graphics queue. The pools have a lock apart, and what a thread records it records unlocked, from the pool it leased ("Command buffers").
- Order between submits is the timeline's: what must run after other work waits for its value (`Submit`'s return, `AfterSubmitted()`), never for a lock. Two submits to one queue run in the order they were sent.
- `WaitIdle` waits for what was submitted before it; other threads' submits wait for it meanwhile and run after. Call it on the thread whose work must be done (the draw thread, before it destroys what its frames use: a resize, a shader reload). `Device::WaitIdle` is every queue's.
- One queue per family is made, also where a family has more: a queue type's work is one queue's, in the order of its timeline.
- Command pools are reset without `VK_COMMAND_POOL_RESET_RELEASE_RESOURCES_BIT`: on KosmicKrisp that frees Metal command allocators that were never reset, and freeing one Metal has not had back yet aborts in the driver. A rare abort in `vkDestroyCommandPool` at exit on KosmicKrisp is unexplained.
- Where the device runs async compute, a frame's resources are used by both queues, with timeline waits between them (rendering.md, "Two queues"). Where the general layout is a queue's own (`DeviceLimits::generalLayoutShared` false: D3D12, whose general layout is its queue type's common layout), an image in it moves to the other queue by a hand-off: `CommandEncoder::ReleaseOwnership` on the queue holding it, then `AcquireOwnership` on the other, in a submission that waits for the release's. D3D12's go through its common layout, and their barriers wait for no work of their lists (the queues' fences order the queue left). A compute list takes no render target or depth layout, nor clears (D3D12's clears are a render target's).
- On Vulkan, where the device runs async compute (asked for: `RHIInitializationData::asyncCompute`) and the compute queue is a family apart, every resource is shared concurrently by the device's distinct families (graphics, compute, transfer: `Device::GetSharedQueueFamilies`), as the swapchain's images are where another family presents: the compute queue's passes read what the frame graph doesn't track, which ownership transfers would need declared, and those of the uploads are skipped for shared resources. Elsewhere each is one family's at a time, as sharing costs some (frames a few percent longer where nothing runs on the compute queue). A compute family's command buffers (`IsComputeOnly`) leave the graphics stages and accesses out of their barriers.
- NVIDIA's D3D12 driver loses the device where a kernel holding more than about 5.4 KB of local memory a thread (arrays indexed by a variable, spills) runs on one queue while the other has work, whatever the dispatch's size and whatever the other queue runs; with little video memory left, less already hangs it. One queue at a time, and Vulkan on the same gpu, run far more. So where `DeviceLimits::asyncLargeLocalMemory` is false (D3D12), gfx keeps the frame on the graphics queue while its shaders traverse the BVHs (software ray queries, `FrameInputs::hardwareRayQueries`): each traversal call keeps its stack in local memory, and inlined, a kernel tracing from ten places holds ten (8 KB a thread in the reflections' and the GI resolve's). One stack shared by a kernel's traversals would have to be a `static` array, which HLSL zero-initializes at every thread's start (no DXC option skips it), and the stackless traversals tried were slower on Vulkan. D3D12 can't read a kernel's local memory; Vulkan's statistics give NVIDIA's (`SPEEDO_PIPELINE_STATISTICS=1`, see "Pipeline caches").

## Descriptor sets: redundant updates consume the pool

- Binding a dirty set (`BindDescriptorSetAuto` → `InternalUpdateDescriptorSet`) takes a fresh set from the current `DescriptorSetArray` (16 sets), allocating a new array when full; old arrays are not recycled. So `SetDescriptorData` skips writes whose value is unchanged (`pipeline::SameBinding`), or per frame rewrites would exhaust the pool (`VK_ERROR_OUT_OF_POOL_MEMORY`).
- A layout whose bindings change at every dispatch can hand its sets over (`Pipeline::TakeDescriptorSets(layout, set)`), destroyed once the gpu is done with the commands that bound them. They are freed in a timeline callback on an executor thread while the draw thread allocates from the same pool, so every allocation, free and reset holds `Pipeline::myDescriptorPoolMutex` (Vulkan requires external synchronization).
- The environment filter's set is pushed instead (`Pipeline::CreateLayout`'s `pushDescriptorSets`): its layout has `VK_DESCRIPTOR_SET_LAYOUT_CREATE_PUSH_DESCRIPTOR_BIT` and no partially bound bindings (a push layout allows no binding flags), every binding must be set before the first kernel, and at most 32 push descriptors are allowed. Other layouts hold larger arrays and cannot be pushed.
- A handle equal to the one set is not necessarily the same object: drivers reuse destroyed handles, so objects destroyed and remade with the gpu idle can come back unchanged-looking and leave a set holding destroyed descriptors. `Scene::CreateOutputDependentObjects` therefore calls `Pipeline::InvalidateDescriptorSets` after setting them.
- Loaded resources install on the draw thread via `rhi.drawCalls`, take the place of the scene's members (`std::exchange`), and the previous one is freed via `RetireAfterGraphicsWork` once in-flight work is done.

## Pipelines own their layouts, by name

A layout belongs to the `rhi::Pipeline` that created it: `CreateLayout(name, shaderSet)` registers it under its name and `GetLayoutHandle(name)` finds it (`"Main"`, `"VertexZPrepass"`, `"Environment"`); binding another pipeline's layout trips `BindLayoutAuto`'s ENSURE. A pipeline's descriptor sets hold one value per binding, so two scenes cannot share one: each `gfx::Scene` is given its own pipeline (`Scene(rhi, pipeline, views, output)`; the window's uses `Device::GetPipeline()`).

What is shared and what a recording has bound are two objects:

- The `Pipeline` holds the layouts, the pipelines made (their map, under its mutex) and the descriptor sets' values: `SetDescriptorData(layout, name, value, set)` names the layout it writes into. A set's state is made with its layout and is its own allocation, locked for itself, so the map of them is only read while anything records.
- A `Pipeline::Binding` (`rhi::PipelineBinding<G>`) is what one recorder has bound of it: the layout and bind point, the render target, and the graphics and compute state the pipelines it binds are made from (`BindLayoutAuto`, `SetRenderTarget`, `BindPipelineAuto`, `BindDescriptorSetAuto`, `PushConstants`, the requests). It is a value of whoever records (the renderer keeps one per recorder of its frame graph, `FrameGraph::PassContext::recorder`; the environment filter and the ImGui renderer one each), so several record with one pipeline at once. Binding a layout finds its sets' states once; its shader stages are made again only when the layout or the pipeline's layouts changed (the layouts' generation, which `CreateLayout`, `ReplaceShaders` and `ReplaceLayout` advance), not at every bind.

`Pipeline::ReplaceLayout` makes a named layout again from a set whose resources differ (used to switch the ray queries' shader variants): what was set is carried into the new layout's binding of the same shader variable where the type matches and the descriptor count is at least as large, old layouts and sets are destroyed, pipelines remade. The old handle names nothing after it, and a binding binds its layout again (it ENSUREs that the layouts are as they were when it bound). The gpu must be idle; it does nothing while a pipeline is being made.

A layout may hold several entry points of a stage (the Main layout's vertex ones, `VertexMain` and the Ocean Light beams' lean `VertexOceanLight`, and its fragment ones): a graphics pipeline runs its variant's (`GraphicsPipelineVariant::vertexShader` and `fragmentShader`, each by its order among the layout's of that stage), a compute pipeline `ComputePipelineVariant::entryPoint` of the compute ones. gfx names them by an enum per layout and stage (`gfx/entrypoints.h`: `MainKernel`, `MainFragmentShader`, ...), with the names in its order that the layout is compiled from, held to it at compile time.

## Pipeline caches: kept in check

Vulkan and D3D12 keep the pipelines they made in the profile, beside or in the file `PipelineCreateDesc::cachePath` names. Vulkan keeps a file per pipeline (`rhi/pipelinefiles.h`): a run reads those of the pipelines it makes and no others, a file's time is its last use, and at exit the least recently used go while they hold more than `kPipelineFilesByteCount`, down to three quarters of it (`EvictLeastRecentlyUsed`; `rhitest` checks it). D3D12's library is one file, bounded by `kPipelineCacheByteCount`.

- Vulkan with `VK_KHR_pipeline_binary`: no `VkPipelineCache`; each pipeline's binaries are a file in `pipeline.binaries/` (`rhi/vulkan/pipelinebinaries.h`, `BinaryStore`), named by the pipeline key (`vkGetPipelineKeyKHR`) and headed by the driver's vendor, device and cache uuid. A pipeline whose file exists is made from it (another driver's, or a refused one, is made again); otherwise it is compiled with `VK_PIPELINE_CREATE_2_CAPTURE_DATA_BIT_KHR` and written. `SPEEDO_PIPELINE_BINARIES=0` leaves the extension out.
- Vulkan without it (KosmicKrisp): a `VkPipelineCache` of its own for each pipeline, its data a file in `pipeline.caches/` (`rhi/vulkan/pipelinecache.h`, `CacheStore`), since a cache's data is all or nothing and one for all pipelines could only be started over whole. The file is named by a hash of the pipeline's shaders' code (`Pipeline::InternalNoteShaders`), entry points, variant and render target formats, so a shader edit makes new files for the pipelines that run it alone. The name only finds the file: what in it is the pipeline's is the driver's to say, and one that isn't is made again and written.
- KosmicKrisp's cache holds the MSL it translated a shader to, not what Metal compiled of it: that is Metal's own cache's (below), which its pipelines need as the Metal backend's do.
- D3D12: the library notes every state used (`PipelineCacheObject::used`); at exit, if over budget, a new library of those alone replaces it (`pipelinecache::Close`).
- Metal: every pipeline is made by the device's Metal 4 compiler, from the binary archive an install ships where it has the pipeline (`pipelines.mtl4archive` beside the precompiled shaders, or `SPEEDO_METAL_ARCHIVE`'s); a checkout has none and compiles each, relying on Metal's own shader cache. `SPEEDO_METAL_ARCHIVE_RECORD=<file>` records every pipeline compiled into an archive written at exit, as `scripts/package.ps1` does; what an archive missed (a pipeline the packaged scenes didn't make) is reported at exit. An archive without binaries for the Mac's gpu doesn't load at all (`newArchive` fails): the client says so and compiles every pipeline.
- Metal's own shader cache (libraries and pipelines, for both backends on macOS) is on disk in the user's cache folder, one for all programs outside an app bundle, in files of about 1 GB at most. A full one loses what was just put in it, so clients made the same pipelines again and again. `metal::ConfigureCache` (`rhi/metal/cache.h`) gives Speedo's processes a folder of their own there, `speedo` (`DIRHELPER_USER_DIR_SUFFIX`, which libSystem reads; one set already is left), shared by every profile, and empties it at startup once a file of it is nearly full.
- The driver's own cache is configured in layering.md, "Pipelines made without waiting".
- `SPEEDO_PIPELINE_STATISTICS=1` (Vulkan, where the device has `VK_KHR_pipeline_executable_properties`) compiles each pipeline anew, in no cache and from no binary, with the driver's statistics captured, and prints them a line per stage (`pipeline statistics: ...`): NVIDIA's registers and local memory a thread among them, its `Local Memory Size` 2^36 (68719476736) more than the bytes.

## `rhitest`: rhi checked against Vulkan

`src/tools/rhitest.cpp` (kernels `rhitest*.slang`) tests rhi generic in the backend: compute, images, an image in the general layout handed between the compute and graphics queues (`RunQueues`), the environment kernels, draws, indirect draws and blits, compared against Vulkan.

## A device that can't run a backend

What a backend needs of the hardware or its driver is checked with `REQUIREF` (`rhi/unsupported.h`), not `ENSUREF`: no driver or GPU (Vulkan's `vkCreateInstance` failing with `VK_ERROR_INCOMPATIBLE_DRIVER`, no physical device, no adapter), Vulkan 1.4 and its required features and extensions, Metal 4 (`MTLGPUFamilyMetal4`: a macOS virtual machine's paravirtual gpu lacks it), D3D12's feature level 12.1, shader model 6.8, enhanced barriers and resource binding tier 3. It isn't a bug, so it neither traps nor writes a crash report: `rhi::Unsupported` prints the message (what is missing, and what to do: update the driver, or the Mac that runs Speedo), hands it to the handler the application set (`rhi::SetUnsupportedHandler`) and ends the process with status 1. The client's handler shows it in the system's alert (`platform::ShowErrorDialog`) where a person launched it, and not in an automated run (`client::AutomatedRun`: headless, `SPEEDO_BACKGROUND=1` or `SPEEDO_AUTOLOAD_EXIT`), whose log has it. `rhitest` sets none: the message alone. `ENSUREF` stays for what the code gets wrong.

## Crash reports

A fatal Vulkan result or a hang writes a crash report in every build (`rhi/crashreport.h`, `rhi/vulkan/crashreport.cpp`). `VK_CHECK` checks in every build and hands errors to `vk::crash::ReportFatal`. The first thread to meet one writes `<user profile>/crashes/crash-<time>.json` (`SetCrashReportDirectory`, set by the client) while the others wait, then traps. A report has:

- The kind, result, a signature (a hash of vendor, driver version, kind, result, first pass in flight and fault type, so one cause groups across machines), build, platform, device, driver and tools loaded.
- Breadcrumbs: the frame graph's passes (`CrashBreadcrumb`) written by the gpu as each begins and ends, with `VK_AMD_buffer_marker`, else `VK_NV_device_diagnostic_checkpoints` (sequence numbers, never pointers), else none. `SPEEDO_CRASH_BREADCRUMBS=markers|checkpoints|none` forces one. D3D12's are markers too (`d3d12::BeginCrashMarker`): `WriteBufferImmediate` into a ring in the host's memory per queue type (a buffer has one writer at a time across queues), listed in the device removed report with each one's queue, beside DRED's breadcrumbs, whose contexts name no pass.
- The device fault (`VK_EXT_device_fault`) and the objects bound around the faulting address (`VK_EXT_device_address_binding_report`, through the messenger `crash::CreateMessenger` makes just before a device that enables it), including recently unbound ones, so a write to freed memory names what was freed.
- The last 64 submits and the last 256 application events (`rhi::CrashEvent`), stamped with the frame (`CrashFrame`).

Hangs:

- A wait without a timeout waits at most `SPEEDO_GPU_HANG_TIMEOUT` seconds (default 20, 0 for never) and reports a hang (`vk::crash::WatchedWait`). The test scripts raise it, since many clients starting together stall one another.
- The main thread never waits for the draw thread; it watches it (`rhi::CrashWatch` against `CrashHeartbeat` at each `Draw`), catching a draw thread blocked in a call with no timeout.
- Work that makes progress where no heartbeat can tell (a cold pipeline creation in the driver) is a busy span (`rhi::CrashBusy`), which the watch gives 120 s.
- `SPEEDO_CRASH_TEST=hang` makes frames from the 100th wait for a semaphore nothing signals, to check reports end to end (with `SPEEDO_GPU_HANG_TIMEOUT=3`).

With the Crash Diagnostic Layer loaded, no breadcrumbs are recorded and the report defers to the layer's dump (`<home>/cdl/<time>/cdl_dump.yaml`); the reporter waits 3 s before trapping so the layer can write it. KosmicKrisp's instance host allocations are zeroed (`instance.cpp`) because its vendor id was otherwise uninitialized memory.

## Vulkan 1.4

The instance asks for Vulkan 1.4 (`kVulkanApiVersion`, `rhi/vulkan/utils.h`) and only devices that support it are candidates (`DetectAndCreateDevices`). What 1.1 to 1.4 made core (dynamic rendering, synchronization2, dynamic cull mode, shader draw parameters, push descriptors, tooling info) is called as core, not through extensions.

- Features come in `PhysicalDeviceInfo`'s version structs (`deviceFeatures11Ex` to `deviceFeatures14Ex`), then the extensions' (`deviceFeatureParams`). The device is made with the whole chain, so it enables every feature it has; `Device` checks by name the optional ones the renderer needs.
- Present ids and waits (`Swapchain::WaitPresented`): VK_KHR_present_id2 and VK_KHR_present_wait2 where the device has them, each swapchain taking them as its surface supports them (`VkSurfaceCapabilitiesPresentId2KHR`, ...: made with their flags, its presents with a `VkPresentId2KHR`, its waits `vkWaitForPresent2KHR`), and none for a swapchain whose surface lacks them; the first versions only on a device without the second, as they promise every surface, which not every window system keeps. Their features are chained, and their extensions enabled, only where the device presents.
- On macOS, KosmicKrisp must report 1.4, or no device is a candidate.
- A driver or device short of 1.4 or of a needed feature or extension ends the client with a message saying so (see "A device that can't run a backend").

## Formats the device picks

`Device::FindSupportedFormat` returns the first of the candidates whose support covers the `FormatFeature`s asked. `kStorageWrite` is a storage image written by shaders declared without a format (slang's `WTexture`, written only), so that its format is the device's: Vulkan's `STORAGE_WRITE_WITHOUT_FORMAT` format feature (1.3's flags2; the `shaderStorageImageWriteWithoutFormat` feature is required), D3D12's typed UAV store, and on Metal any uncompressed color format (Apple's gpus write RG11B10Float, which a read-write texture can't be). gfx keeps the aerial perspective's light in `kB10G11R11UfloatPack32` so, rgba16f where a device can't.

## Gotcha: explicit specialization ordering

Calling an explicit specialization before defining it in the same `.cpp` instantiates the primary template and errors with `explicit specialization of 'X' after instantiation`. Define `Swap()`'s specialization before the move members that call it, and place `IMPLEMENT_OBJECT_GETINSTANCE`/`IMPLEMENT_DEVICEOBJECT_GETDEVICE` after any specializations the macro calls (for example `GetRHI<kVk>()` in `vulkan/rhi.cpp`).

## Gotcha: delegating constructors run their arguments before the base exists

Many types create their gpu handle in the argument list of a delegating constructor (`: Foo(std::forward<CreateDescType>(desc), [this, &desc] { /* create handle */ }())`). That runs before the `DeviceObject` base is initialized, so `GetDesc()`, members and the no-argument `GetDevice()` read uninitialized memory there.

- Read from the incoming `desc` instead: `desc.device`, `GetDevice(desc.device)` where the `Device` object is needed, `CreateDeviceObjectCreateDesc(name, desc.device)` for children. `GetInstance()` is safe. Do not pass references into `desc`, which is moved into the base first.
- Serialized create-descs carry only `uuid`, never `instance`, `device` or `name`. Code that builds a desc from a file or cache must fill those in and replace the `uuid` with `uuids::NewUuid()`. A derived desc with extra fields needs its own `serialize()` (see `ImageCreateDesc`). When a serialized layout changes, bump the `cache-vN` tag in that loader's params hash.
- `GetDevice()` resolves through `GetRHI<G>()->GetDevice(handle)`, which finds only devices already stored in `RHI::myDevices`; that is why `Device` creates its queues and pipeline from the `RHI` constructor.
