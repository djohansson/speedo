# Queues without the frame's lock

Recording a frame takes no queue lock, and a submit holds one only for the submit itself, so that loads, async compute and the frame's passes can record at once on the executor's threads and more of the frame can be in flight. The user's call: the renderer is gpu-bound now, but the game world's side will make the cpu's share matter.

## Where it starts

- A queue type's state is `rhi::QueueTimelineContextData` (its timeline semaphore and counter, its family, a ring of `Queue`s each with the fences of its last submits) behind a `core::ConcurrentAccess`. Everything goes through `Write()`: `Draw()` holds the graphics queue's for the whole frame, recording included, and where the transfer type aliases the graphics queue's context (one family: KosmicKrisp) a load's upload waits for the frame.
- The command pools are the `Queue`'s, two of them, swapped and reset each frame (`SwapAndResetPool`) once the fences of the queue's last use are waited for. With one queue in the ring (Metal, D3D12, a Vulkan family of one queue) that is the frame before: the cpu waits for the gpu to finish a frame before it records the next (Metal's submits have no fences, so its frames wait only for their slot). With several (a desktop Vulkan family of many) it is the frame that many frames back.
- The timeline's value is taken by the caller (`++graphics.timeline`) and must be submitted in order; Vulkan wants a `VkQueue` and a `VkCommandPool` used by one thread at a time.
- A frame is recorded by one thread into one graphics command buffer (and one compute one beside it where the device runs async compute), split where a submission must wait for the other queue (`gfx::FrameQueues`).

## Design

- **One queue per queue type.** The ring goes: each frame's work waits for the frame before's on the timeline whichever `VkQueue` runs it, so the queues of a family ran nothing side by side; what the ring gave a family of many queues, frames recorded while earlier ones run, comes from the pools instead (below), on every backend. `core::CircularContainer` goes with it.
- **`rhi::Queue` is the queue type's whole state** and locks for itself: its backend queue, its timeline semaphore and the last value submitted, its family. `Device::GetQueue(type)` returns it (aliased types the same object, as now). `Submit(waits, commands, callbacks)` takes the queue's mutex, gives the submission the timeline's next value, submits and returns the value; `GetSubmittedValue()` is the last one, to wait for all the queue's work so far. `Present`, `WaitIdle` and the callbacks' collection lock the same way. No caller holds a queue's lock, so none can hold two.
- **Command pools are leased from the queue** (`Queue::AcquirePool()`), each one thread's while it holds the lease, any thread's after. A lease given back is reused once the queue's timeline has reached the value submitted last when it was returned, i.e. once the gpu is done with everything recorded from it: no fences, no frame parity. A frame takes a pool for each thread that records it and returns them as it submits; the pools in use follow the frames in flight (their slots, `SHADER_TYPES_FRAME_COUNT`) on every backend.
- **Recording needs no lock.** What a caller of `Write()` relied on the lock for beside the queue (the draw thread's order of updates and frames) is the draw thread's own: `RHI::drawCalls`, `Scene::Update` and the frame run on it as now.
- **The frame graph records passes on tasks.** Passes that neither wait for each other nor share a render target's pass are recorded into command buffers of their own, each from a leased pool, on the executor (`ForEach`), and submitted in the graph's order. Their barriers are worked out before (the graph's schedule), so that a pass's recording reads no other's state.

## Stages

Each a commit with targeted checks; the tiers and the timings once at the end.

1. The ring out: one `Queue` and its last submits per queue type, Vulkan's the family's first queue. `core::CircularContainer` removed.
2. Pools leased from the queue and reused by the timeline; submits return no fences (Vulkan made one a submit); `SwapAndResetPool` and the frame's fence waits go.
3. `Queue` locks for itself and gives out the timeline's values; `QueueTimelineContextData` and its `ConcurrentAccess` go; `Draw()` holds no queue lock.
4. The frame graph's passes recorded on tasks, measured first: `Draw`'s cpu time recording and submitting against the gpu's frame.

## Not in it

Frames whose recordings overlap (frame N+1 begun while N records) need the scene's, the views' and the frame graph's state per slot. Frames overlapping on the gpu need the wait for the frame before dropped where a pass doesn't read it.
