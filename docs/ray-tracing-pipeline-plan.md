# Ray tracing pipelines plan: reordering the traced passes' threads

Every ray is traced by ray queries, inline in compute and fragment shaders (`bvhtrace.slang`), or through gfx's BVHs where the device has no ray queries. Whether `VK_KHR_ray_tracing_pipeline` (D3D12's state objects and `DispatchRays`) would make the heaviest traced passes faster: what it would give, where, and the steps to find out.

## What a ray tracing pipeline gives that ray queries don't

- **Shader execution reordering (SER).** The one clear gain. The threads of a dispatch are regrouped by a key between tracing and shading, so that a warp shades rays that met the same material in the same place, rather than 32 rays that met 32 different things: the divergence and cache misses of the hits' shading are what our traced passes stall on (Reflection Trace at 10 to 15% of the SMs' throughput, its warps waiting on instruction fetches). Reordering is allowed only in ray generation shaders on every API: `MaybeReorderThread` in HLSL (Shader Model 6.9), `OpReorderThreadWithHintEXT` and `OpReorderThreadWithHitObjectEXT` in SPIR-V (`SPV_EXT_shader_invocation_reorder`, "allowed only in RayGenerationKHR execution models"). Compute and fragment shaders can't reorder (the Vulkan proposal: their layout and shared memory are exposed to the program). So no gain is to be had from ray queries where they are; it takes a raygen shader.
- **A raygen shader doesn't need hit shaders.** It can trace with ray queries (or anything else) and reorder by a key of its own (`ReorderThread(hint, bits)`, 16 bits at most), or by a hit object made from a ray query's committed hit (`HitObject::FromRayQuery`, `OpHitObjectRecordFromQueryEXT`), then shade inline as now. The shader binding table holds the raygen record alone. So the traced code stays as it is, and the reorder key can come from our own hit, which keeps `HARDWARE_RAY_QUERY` picking only how a ray is traced.
- **Hit shading in closest-hit shaders**, each compiled apart from the raygen shader. Their registers are their own, so the raygen shader's occupancy isn't set by the hit's shading (our traced kernels sit at the 255-register cap, spilling: Main Transmissive's fragment 3.7 KB of local memory a thread, Reflection Trace about 3 KB). The cost is the live state saved across each `TraceRay` to the ray tracing stack, and the code moved into hit groups. Only worth it if reordering leaves the passes register bound (step 4).
- **Not the traversal.** Ray queries and `TraceRay` use the same hardware. Any-hit shaders for alpha masks against the ray query's candidate loop (`GiAlphaMask`): no gain is known.

The devices: this machine's NVIDIA driver (621.47, RTX 4070 Ti SUPER) has `VK_EXT_ray_tracing_invocation_reorder` and says it reorders (`rayTracingInvocationReorderReorderingHint` `REORDER_EXT`; a device may treat it as a no-op and say so). D3D12: Shader Model 6.9 and `D3D12_RAYTRACING_TIER_1_0`, with `ShaderExecutionReorderingActuallyReorders` saying the same. Microsoft's sample gained 40% on an RTX 4090 and 90% on Intel's Arc B, in a scene built to diverge (games gain less). The toolchain has it already: Slang 2026.22 emits the EXT reorder and `OpHitObjectRecordFromQueryEXT`, the Vulkan headers are 1.4.363. To check: whether the D3D12 runtime we use (the system's, no Agility SDK redistributed) takes Shader Model 6.9, and whether AMD's drivers reorder. Metal has no raygen stage (its ray tracing is intersector objects and function tables called from compute) and no reordering.

## Where it would apply

The passes that trace most (headless 1920x1080; GI's own rays are inside the GI pass, about 3 ms settled in Bistro):

| Pass | Sponza | Bistro | San Miguel | classroom | glass-of-water | Kernel |
|------|--------|--------|------------|-----------|----------------|--------|
| Reflection Trace | 0.46 | 1.80 | 1.29 | 0.55 | 1.16 | `ComputeReflectionTrace`: no group memory, no wave operations |
| GI Near (the gather's rays) | 0.54 | 1.39 | 1.49 | 0.56 | 0.25 | `ComputeGiNear`: to check |
| GI (probe and cache rays among its steps) | | ~3 | | | | `gi.slang`'s trace kernels: wave operations in places, to check per kernel |
| Main Transmissive | | 1.01 | 0.64 | | 4.04 | a fragment shader: can't reorder |

Shadow Trace, the emitters' passes and Caustics are each under 0.35 ms.

A raygen shader has no workgroup: no group memory, no group size, and a reorder changes which threads share a wave. So a kernel that uses group memory, or wave operations across threads, either stays compute or splits at that point. Main Transmissive reorders only once its fragments' rays are traced in a pass of their own between Transmissive Prepass and Main Transmissive (the nearest transmissive layer is shaded once a pixel, so a ray set a pixel), as Reflection Trace does for the visibility buffer: that split helps its registers in compute too.

## The design

- **One body, two entries.** A traced kernel's body takes its thread's index; a compute entry calls it where the device has no ray tracing pipelines (Metal; Vulkan or D3D12 without them), a raygen entry (`DispatchRaysIndex`) where it has them. The body calls `TracedReorder(key, bits)` between its tracing and its shading: a reorder in the raygen entry, nothing in compute (`__stage_switch`, as `RayQueryWatchHere`). The key is what the ray met (hit or miss, the material, a few bits of the instance), from `BvhHit`, whichever way it was traced.
- **rhi.** A ray generation pipeline of one raygen shader on the compute pipeline's layout (the same descriptor sets and push constants), its one-record shader binding table kept with the pipeline (`shaderGroupBaseAlignment`), dispatched by width and height (`vkCmdTraceRaysKHR`, `DispatchRays`). On the compute queue too: both APIs allow it there. `DeviceLimits::rayTracingPipeline` (Metal's exception: it has none) and `DeviceLimits::invocationReorder` (whether the device reorders, from the property above). The pipeline caches as the compute pipelines are; whether `VK_KHR_pipeline_binary` covers ray tracing pipelines on this driver is to check.
- **Portable by default.** The raygen entry is the general method where ray tracing pipelines exist; where the device doesn't reorder (the property says so), the plain compute entry, since the raygen shader's launch would then cost without the gain (measured in step 0).

## Steps

0. **Prototype, Vulkan, Reflection Trace only.** The raygen entry beside the compute one, rhi's pipeline and its dispatch for Vulkan alone, `SPEEDO_RAY_TRACING_PIPELINE=0` to compare. Measured interleaved on warm pipelines in Bistro, San Miguel, glass-of-water and the classroom: the compute entry, the raygen entry without the reorder (the launch's own cost) and with it, by a couple of keys (hit or miss and the material; the instance as well). Captures within their noise of the compute entry's. If the gain isn't clearly beyond the runs' spread, stop here and keep the findings.

   Done, and stopped here: the gain isn't worth what it takes. The prototype is on the local branch `rt-pipeline-prototype` (the raygen entry sharing `ReflectionTrace(uint2)` with the compute one, `TracedReorder` after the first query, rhi's `TraceRays` for Vulkan: a raygen-only shader binding table, the sets bound and pushed again at the ray tracing bind point). Measured headless at 2560x1440, 1200 frames, two interleaved rounds, nothing on the compute queue (RTX 4070 Ti SUPER, driver 621.47), Reflection Trace and the frame in ms:

   | | compute entry | raygen, reordered by the mesh | by hit or miss | not reordered |
   |---|---|---|---|---|
   | Bistro | 3.03, 22.49 | 2.90, 21.85 | 3.02, 22.60 | 3.02, 22.56 |
   | San Miguel | 2.15, 19.99 | 2.14, 19.72 | 2.15, 19.78 | 2.15, 19.85 |

   Only the reorder by the mesh (8 bits: hit, and a hash of `firstIndex`) gains, 0.13 ms in Bistro, and nothing in San Miguel; the raygen launch itself costs nothing. Its pictures matched the compute entry's within their noise; they weren't compared with the source's before the prototype. And the `case _raygen:` labels the shared code's `__stage_switch`es need slowed the compute kernels wherever the module had no raygen entry (Bistro's frame 22.3 -> 29.4 ms: GI Near, Main Visibility and Reflection Trace; not where the module held the raygen entry): a device without ray tracing pipelines would pay that, so the labels would have to be compiled only where the raygen entry is.

   Why the reorder can't pay yet: Nsight's counters (Bistro, base clocks) show the traced kernels bound by their registers, not by divergence. Reflection Trace keeps the SMs 10% busy, its warp launches stalled for registers 29 to 37% of the time; `ComputeReflectionTrace` has 128 registers, 830 KB of code and 2.9 KB a thread spilled to local memory. The raygen entry ran twice the warps (29% active against 15%) and drove the DRAM to 55% against 21%: the spills. GI Near is alike (168 registers, 313 KB, 416 B spilled). So first the spills, then the hits shaded apart from the tracing (a trace pass writing the hits, a shade pass after a sort by the material: the reorder's gain in compute, on every backend). Steps 1 to 4 wait for those.
1. **rhi proper.** D3D12 (a state object, Shader Model 6.9), the limits, validation (Vulkan's layer, D3D12's debug layer), the pipeline caches, `HARDWARE_RAY_QUERY` 0 and 1.
2. **The other traced kernels**, each where step 0's measure says it gains: GI Near's rays, the GI pass's trace kernels (after checking their wave operations), the emitters' and caustics' if worth it.
3. **Main Transmissive's rays in a pass of their own** (above), then reordered.
4. **Closest-hit shading**, only if the profiles still show the traced kernels register bound after the reorder.

## Sources

- HLSL shader execution reordering: https://microsoft.github.io/hlsl-specs/proposals/0027-shader-execution-reordering
- D3D12 shader execution reordering (Shader Model 6.9): https://devblogs.microsoft.com/directx/shader-execution-reordering/
- `VK_EXT_ray_tracing_invocation_reorder`: https://docs.vulkan.org/features/latest/features/proposals/VK_EXT_ray_tracing_invocation_reorder.html
- `SPV_EXT_shader_invocation_reorder`: https://github.khronos.org/SPIRV-Registry/extensions/EXT/SPV_EXT_shader_invocation_reorder.html
- Slang's shader execution reordering: https://shader-slanggithubio-aidanfnv-wip.readthedocs.io/en/latest/external/slang/docs/shader-execution-reordering.html
