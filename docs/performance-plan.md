# Performance: how frame time and the lighting's convergence are measured

The client is meant to grow into a cross-platform game platform, so performance work favours general methods that scale with content and run everywhere, with a platform's exceptions named for what it lacks. Two things are measured: what each feature and pass costs in frame time, and how many frames and seconds the indirect lighting takes to settle from a cold start. `scripts/perfbaseline.ps1` runs both at fixed scene poses and `src/tools/convergence.cpp` analyses the settling. The two are one problem, since the lighting settles over frames and a faster frame settles sooner.

## Measuring frame time

The measure is the draw thread's frame time, printed at exit with `SPEEDO_GPU_TIMINGS=1`: the median over half second windows, in fifo present mode. Where the gpu is what holds the frames back it is the gpu's time: the draw thread waits for the last frame that read its frame slot (one fewer than `SHADER_TYPES_FRAME_COUNT` frames in flight at most), so its frames come as fast as the gpu finishes them. The line after it has the draw thread's share by phase (`FrameStats::Phase`): a wait (or an acquire, in a window) of most of the frame time says the gpu holds the frames back, and update, record and submit are what the cpu spends on a frame; the `pass recording` line says which passes the recording goes to. On KosmicKrisp this is the measure to use, since its gpu timestamps miss compute passes and the `Frame` scope undercounts a compute heavy frame.

- **Warm pipelines.** The first run after a shader change draws with generic pipelines and is slower. Measure after the lighting's warm-up too: the surface cache traces more rays for its first frames, which the client times apart as "frame time warming up".
- **Interleave the runs compared**, the default first and last. The gpu's clock drifts between runs and sessions, so only numbers from one session compare; a session far over its usual baseline is a machine problem.
- **Windowed, not headless**: runs use `SPEEDO_BACKGROUND=1`, fifo and no ui. On macOS the script keeps the display and system awake.

A feature's or pass's cost is the frame time it frees when left out. A pass can decide others' work (GI Light and GI Flags gate the passes after them, the shadow atlas feeds the classification), so its row includes that.

## scripts/perfbaseline.ps1

`pwsh scripts/perfbaseline.ps1 -Preset <preset> [-Scenes bistro,sanmiguel,sponza] [-Features] [-Passes] [-Convergence] [-Size WxH] [-Work <dir>] [-Frames <n>] [-ConvergenceFrames <n>] [-Stride <n>] [-KeepCaptures]`; with no mode switch it runs all three. Tables go to `<work>/baseline.md`. `-Frames` is how many frames each feature and pass run lasts, `-ConvergenceFrames` how many the convergence run draws. San Miguel loads from its extracted archive, so open `San_Miguel.zip` in the client once first.

- **`-Features`**: everything on, each feature off in turn (`SPEEDO_GI`, `SPEEDO_GI_NEAR`, `SPEEDO_GI_CACHE`, `SPEEDO_EMISSIVE_LIGHTS`, `SPEEDO_TRACED_SHADOWS`, `SPEEDO_SHADOWS` set to 0), all of them off, and the sun moving (`SPEEDO_TIME_SPEED`).
- **`-Passes`**: one frame graph pass left out at a time with `SPEEDO_SKIP_PASSES` (the GI pass by its steps). The culls and pre-passes stay in, since leaving them out changes what everything after them draws.
- **`-Convergence`**: from a cold start at the pose, still, at the exposure auto exposure settled on (it settles by time and would be measured with the lighting). The pose is repeated in a file for `SPEEDO_CAMERA_PATH=@<file>`, every `-Stride`-th frame is captured with `SPEEDO_CAPTURE_PATH` and `SPEEDO_CAPTURE_PATH_STRIDE`, then `convergence` runs; captures are deleted unless `-KeepCaptures`.

## scripts/asynccompute.ps1

`pwsh scripts/asynccompute.ps1 -Preset <preset> [-Api vulkan|metal|d3d12] [-Scenes bistro,sponza] [-Sets <name>,...] [-Custom 'name=Pass A;Pass B'] [-Frames <n>] [-Rounds <n>] [-Size WxH] [-User <dir>] [-Work <dir>]`: which passes gain from the compute queue (backends-plan.md, "Async compute"). It runs the client headless once for each set of passes (`SPEEDO_ASYNC_COMPUTE`), one client at a time, the sets one after the other and that `-Rounds` times over, after a warm-up run that isn't counted. A table for each scene goes to `<work>/async.md`: each set's frame times, their mean against the default set's, the gpu's Frame scope, and the passes the compute queue timed.

- **The sets**: the renderer's default (the variable unset), none, the GI pass, and the GI pass with each of the chains that could overlap the graphics queue's work (the sky's, the traced shadows', the emitters', the near field's, the reflections', the upscaler's and the post passes), with their trace kernels alone, with all four chains, with everything, and the chains without the GI pass. `-Sets` picks among them by name; `-Custom` adds one (exact pass names, compute passes only: a pass with attachments fails its run, which the table says).
- **The scenes**: Bistro at the pose and settings of the 30 Hz measurements (`SPEEDO_QUALITY=device`, the fog, the exposure pinned), Sponza at its benchmark pose; both with the surface cache taken for settled from its 257th update (`SPEEDO_GI_CACHE_SETTLED_FRAMES`). Variables set outside pass through (`SPEEDO_RAY_QUERY`, `SPEEDO_REORDER_PASSES`).
- **Where it measures nothing**: a set that names passes and lists none on the compute queue ran on a device without a compute queue beside its graphics queue. KosmicKrisp has one queue; D3D12 keeps a frame whose shaders traverse the BVHs on the graphics queue, so its runs want hardware ray queries.
- Before each run it waits until no other client runs on the machine.

## convergence

`build/<preset>/convergence <dir> [--settled <n>] [--blur <pixels>] [--frame-ms <ms>] [--warm-ms <ms> --warm-frames <n>]`. The settled image is the mean of the last captures. Each capture's difference from it is the mean |log2| luminance difference, blurred over `--blur` pixels (default 24: the lighting's error, not its grain). The noise is the last captures' own difference from the settled image: a difference that stays near it is noise, not unsettled light. It prints the curve, the noise, and the frames (and seconds, given `--frame-ms`, with the warm-up at its own time) after which the difference stays under 0.1, 0.05 and twice the noise.

## Open steps

- **Convergence**: blend rates and history lengths as times with a floor in samples, so settling doesn't slow with the frame rate; more rays after a reset or in a new area; a shorter chain of delays; a warm start saved per scene and time of day; static voxels relit over frames when the sun moves. The surface cache's tail is the main item. Still to measure: settling after a change, a camera jump and a time of day change.
- **Cheaper rays**: shadow maps of static casters cached (virtual shadow maps later), and on the software path budgets driven by the frame time and fewer rays for settled probes.
- **Fewer pixels**: the upscaler standing in for the traced shadows', near field's and emitters' own temporal filters; DLSS and MetalFX behind the same interface.
- **Rich worlds**: instances of models, streaming with level of detail, recording on several threads, quality presets aimed at a frame time.
- **Desktop gpu baselines**, with Nsight for per dispatch times.
