# Queues without the frame's lock

Recording a frame takes no queue lock, and a submit holds one only for the submit itself, so that loads, async compute and the frame's passes can record at once on the executor's threads and more of the frame can be in flight. The user's call: the renderer is gpu-bound now, but the game world's side will make the cpu's share matter.

## Where it started

- A queue type's state was `rhi::QueueTimelineContextData` (its timeline semaphore and counter, its family, a ring of `Queue`s each with the fences of its last submits) behind a `core::ConcurrentAccess`. Everything went through `Write()`: `Draw()` held the graphics queue's for the whole frame, recording included, and where the transfer type aliases the graphics queue (one family: KosmicKrisp) a load's upload waited for the frame.
- The command pools were the `Queue`'s, two of them, swapped and reset each frame once the fences of the queue's last use were waited for. With one queue in the ring (Metal, D3D12, a Vulkan family of one queue) that was the frame before: the cpu waited for the gpu to finish a frame before it recorded the next (Metal's submits had no fences, so its frames waited only for their slot).
- The timeline's value was taken by the caller (`++graphics.timeline`) and had to be submitted in order.
- A frame is recorded by one thread into one graphics command buffer (and one compute one beside it where the device runs async compute), split where a submission must wait for the other queue (`gfx::FrameQueues`).

## Design

- **One queue per queue type.** The ring is gone: each frame's work waits for the frame before's on the timeline whichever `VkQueue` runs it, so the queues of a family ran nothing side by side. `core::CircularContainer` went with it.
- **`rhi::Queue` is the queue type's whole state** and locks for itself: its backend queue, its timeline semaphore and the last value submitted, its family. `Device::GetQueue(type)` returns it (aliased types the same object). `Submit(waits, commands)` takes the queue's mutex, gives the submission the timeline's next value, submits and returns the value; `AfterSubmitted()` is the wait for all the queue's work so far. `Present` and `WaitIdle` lock the same way. No caller holds a queue's lock, so none can hold two.
- **Command pools are leased from the queue** (`Queue::AcquirePool()`), each one thread's while it holds the lease, any thread's after. A lease given back is reused once the queue's timeline has reached the value submitted last when it was returned: no fences, no frame parity. The pools in use follow the frames in flight (their slots, `SHADER_TYPES_FRAME_COUNT`) on every backend.
- **Recording needs no lock.** What a caller of `Write()` relied on the lock for beside the queue (the draw thread's order of updates and frames) is the draw thread's own.
- **The frame graph records its passes on tasks** (stage 4, below).

## Stages

1. Done. The ring out: one `Queue` per queue type, Vulkan's the family's first queue. `core::CircularContainer` removed.
2. Done. Pools leased from the queue and reused by the timeline; `Queue::Submit` gives out the timeline's values (the pools' reuse goes by them, so this came with the pools rather than with the lock); submits return no fences.
3. Done. `Queue` locks for itself; `QueueTimelineContextData` and its `ConcurrentAccess` are gone; `Draw()` holds no queue lock, and the loaders submit between a frame's submits.
4. The frame graph's passes recorded on tasks, in the steps below.

## Stage 4: recording on tasks

The passes of a frame are recorded in runs (a run: passes next to each other in the order they record), each run into a command buffer of its own from a pool leased for it, by `TaskExecutor::ForEach` (the draw thread takes runs as the workers do, and runs no other task meanwhile). The command buffers are submitted in the passes' order, so the gpu runs what it ran before: the pictures don't change. The frame's runs are all recorded before the first of its submissions goes out (the graph splits the frame's where a queue waits for the other): the gpu gets the frame's early submissions later than when one thread recorded and submitted them in turn, by less than the recording takes.

What stands in the way is what recording reads and writes besides its command buffer, in rhi's objects and in the renderer. Each is a step, sequential recording kept working after each:

1. Done. **The pipeline's bind state per recorder.** `rhi::Pipeline`'s auto api kept what is bound in the pipeline object (the layout and bind point, the render target, the graphics state they make), which every pass set and read. It is in `rhi::Pipeline::Binding`, a value of the recorder's; the pipeline keeps what is shared and locked already (the layouts, the pipelines' map, the descriptor sets' state, which a binding finds once as it binds a layout). A pass gets its recorder's (`FrameGraph::PassContext::recorder` names it).
2. Done. **The barriers ahead of the recording.** `Execute` first plans its steps (`FrameGraph::InternalPlan`): each pass's queue, and before it the barrier, the transitions (from and to given) and the hand-offs, and where the queues' command buffers are split and submitted, with the resources' states and the images' tracked layouts advanced as before (`Image::SetLayout`, no commands). Then it records, each step from what it was planned with alone (`Image::TransitionFrom`). A pass's callback neither reads nor changes a tracked layout: its clears and mip chains take their layouts as arguments and leave the image in the layout the pass declared, a render target begins with its attachments in their attachment layouts whatever they are tracked in, and its `End` tracks nothing.
3. Done. **Render targets a pass's own.** A render target holds what its pass began it with (the attachments' operations and clear values, the rendering begun), so each raster pass over transients has one, also those with the same attachments. The passes over a bound one (the swapchain's frame, the output's image) share it: they record one after the other, by one recorder (step 5's serial run).
4. Done. **The passes' callbacks**, audited for what they write outside their command buffer. The indirect draws' commands are taken from the frame's `DrawStream` a block at a time, under its lock, each block its recording's own. The output's image is set into its slot of the storage images before the graph executes, not by the passes that write it (a set's values change before the recording, never during it: the passes bind the sets at once). The shadow passes' flag for the next frame's cache is an atomic. What is left takes turns by itself (the pipeline's maps and the descriptor sets' states behind their locks, the gpu profiler behind its own, the breadcrumbs' slots by an atomic counter) or is one pass's alone; the interface's two passes (its uploads, then its draws, which share ImGui's renderer's state) record one after the other, on the serial run of step 5.
5. **The runs on tasks**, where the device can (`rhi::DeviceLimits::parallelRecording`: not D3D12 until its images' layouts are tracked so, which a Windows machine has to see), `SPEEDO_PARALLEL_RECORDING=0` to compare. `FrameGraph::InternalPlanRuns` splits the planned steps into runs (at most `kRunPassCount` passes that record fast, a raster pass alone), `InternalRecordRuns` records them with `ForEach`, each with a recorder that is its thread's meanwhile (the renderer has a `Pipeline::Binding` per recorder) into a command buffer of a pool leased for the run, and `FrameQueues` takes the command buffers in the steps' order (`AppendGraphics`, `AppendCompute`) between its splits and submits; its open command buffers begin only where the draw thread records into them. The serial runs (`PassBuilder::Serial`, and the passes over a bound render target) record on the draw thread after the others. Checked with the validation layer's thread safety checks and the tsan preset, and the quick tier's pictures against the references.

Measured first, and after: the draw thread's phases and the passes' recording times (`SPEEDO_GPU_TIMINGS=1`).

## Not in it

- Frames whose recordings overlap (frame N+1 begun while N records) need the scene's, the views' and the frame graph's state per slot. Frames overlapping on the gpu need the wait for the frame before dropped where a pass doesn't read it.
- With the pools leased the cpu's only wait for the gpu is its frame slot's, `SHADER_TYPES_FRAME_COUNT` frames back, on every backend: where the gpu holds the frames back, that many frames are queued behind it, and what the camera shows is that much older. A wait that keeps fewer frames ahead is a choice of latency against throughput, to make with the game's input.
