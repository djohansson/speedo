# Visual testing: how speedo checks what the client draws

Running the client headless proves that it runs, not that it draws the right thing. Visual testing checks the output: captures are made repeatable (`SPEEDO_REPEATABLE` and the variables that pin the rest), `imagecompare` measures how far two captures differ, and `scripts/visualtest.ps1` runs checks that compare the renderer with its own reference view, another setting of itself, a known answer or a path traced image. Most checks need no stored images, so they hold on every driver and survive an intended change of the look. CI runs them on lavapipe and WARP.

## Running the client for a test

Test and experiment runs are headless: `SPEEDO_HEADLESS=1 SPEEDO_AUTOLOAD_EXIT=<frames> SPEEDO_CAPTURE=<file.bmp> SPEEDO_UI=0 SPEEDO_WINDOW_SIZE=<w>x<h> SPEEDO_CAMERA=x,y,z,pitch,yaw`, from the repository root with a scratch profile (`-u <dir>`). Keep the user folder between runs (`temp/user`, one per client running at once): models, images and environments are cached in it (docs/notes/assets.md, "Caches"), so a new user folder imports every asset again. The scripts make a new temporary `-Work` unless given one; pass a fixed one (`temp/<script>`) to keep their caches. They need no display, so a locked or dark screen doesn't fail them, and the test scripts set `SPEEDO_TRACY=0` so that a profile build's client doesn't buffer Tracy's events. A run is windowed (`SPEEDO_BACKGROUND=1`, which keeps the window behind the others without taking the focus, and `SPEEDO_PRESENT_MODE=fifo`) only where the test needs a window: presentation, fullscreen, the ui's input, and fifo frame times; then the screen must be on. A report of an artifact starts from Edit > Copy Scene's text (the camera and every changed setting as these variables), which Paste Scene and the autoloads take back.

## Repeatable captures

`SPEEDO_CAPTURE=<file.bmp>` saves the frame that `SPEEDO_AUTOLOAD_EXIT=<frames>` ends on. `visualtest.ps1` pins the rest of what varies between runs:

- `SPEEDO_REPEATABLE=1`: when the exit's count starts, the draw thread restarts the frames' sequences and histories (jitter, noise, temporal histories, the indirect lighting) and the animation, and captures the count's last frame itself.
- `SPEEDO_AUTO_EXPOSURE=0` and `SPEEDO_EXPOSURE=0`: a manual exposure.
- `SPEEDO_YEAR`, `SPEEDO_DAY_OF_YEAR`, `SPEEDO_TIME_OF_DAY`, `SPEEDO_LATITUDE`: the sun and moon, which otherwise follow today's date.
- `SPEEDO_TIME_FRAME_SECONDS`: a fixed time step per frame instead of real time.
- `SPEEDO_HEADLESS=1`, `SPEEDO_UI=0`, `SPEEDO_WINDOW_SIZE`: no window, no ui, a fixed size.
- `SPEEDO_LENS=pinhole`, `SPEEDO_LENS_GLARE=0` and `SPEEDO_UPSCALING=balanced`: the default lens, pinned against a prime's focal length, vignetting, distortion and depth of field, without its bloom, and the thresholds were measured at balanced, where the default is performance.
- `SPEEDO_OCEAN=0`, `SPEEDO_GROUND_PLANE=1`, `SPEEDO_GROUND_PATTERN=checker` and `SPEEDO_FOG_BANKS=0`: the models on the checkered ground plane, without the ocean and the fog's banks that the client opens with (the research models' conditions still take the plane away).

The count starts only once every queued install is bound and the scene's pipelines are made, so cold and warm runs match, and a frame of it that drew without a pipeline (a just installed model's draws ask for theirs as they first record) starts it over. `SPEEDO_CAPTURE_COUNT` and `SPEEDO_CAPTURE_STRIDE` save several frames of the count, the same every run. Repeatable is not bitwise identical: float atomics and driver scheduling leave small differences, so every comparison has a tolerance and references are per driver.

## imagecompare

`build/<preset>/imagecompare <reference> <capture>` (`src/tools/imagecompare.cpp`, sharing `capture.h` with `convergence`) takes two images of one size; the reference may be a png. It measures:

- the largest and mean per-channel difference, in levels of 255;
- the share of pixels past 0, 1, 4 and 16 levels, and the bounding box of the differing pixels;
- the mean |log2| luminance difference in stops, sharp and blurred over `--blur` pixels (default 8: the lighting's error rather than its noise);
- the mean luminance ratio in stops, signed: light gained or lost, as against spread differently.

Thresholds fail it with exit 1 (2 on an error): `--max`, `--mean`, `--over <levels>:<percent>`, `--log`, `--log-blurred`, and `--ratio` around `--expect-ratio` (default 0). `--diff` writes the differences amplified 16 times, `--fit` scales a reference of another size to the capture's, and `--self-test` checks the measures on made-up pairs.

## scripts/visualtest.ps1

`pwsh scripts/visualtest.ps1 -Preset <preset> [-Work <dir>] [-Only <names>] [-Skip <names>] [-Size WxH] [-TimeoutSeconds <n>] [-Jobs <n>] [-Validate]`. Each check runs the client once or twice, compares (a consecutive check, `Consecutive` frames of one run, each against the next), and keeps captures, logs and `differences.bmp` under `<work>/<check>`; `-Size` is the window size and `-TimeoutSeconds` how long each client run gets. The client runs go `-Jobs` at once, by default as many as the machine takes (assettest's bounds, `Get-ClientJobs` in `gpu.ps1`; one at a time where they take ray queries on macOS), each worker with a user profile dir of its own made from `<work>/user`; the results print in the checks' order. A check's measures are its own clients', the same side by side as alone. A client crash, timeout, load failure, assert, validation message or sanitizer report fails it too. Thresholds are a few times what was measured when the check was made: a check whose measures move should be looked at, not loosened. `-Validate` turns on the validation layer (Metal's api validation, D3D12's debug layer). A Vulkan client needs a driver; on macOS the mesa port's KosmicKrisp unless `VK_DRIVER_FILES` names another.

| Check | Compares | Scene |
|---|---|---|
| `traced-shadows` | traced shadow view against its many ray reference view | ShadowScene, `neutral.hdr` |
| `shadow-atlas` | default shadow mode against every pixel traced | ShadowScene, `neutral.hdr` |
| `emitters` | emissive lights' view against its reference view | CornellBox |
| `upscaling` | native temporal upscaling against off | SheenChair |
| `furnace` | indirect lighting against the emission alone, a known answer | `FurnaceInterior.gltf` |
| `ray-queries` | hardware ray queries against the software BVH | ShadowScene, `neutral.hdr` |
| `sea-stability` | each of the last 5 frames against the next, the sea standing still | `OceanPier.gltf` |
| `research-cornell-box`, `research-material-testball` | one run against a path traced Cycles image | glTF research set |

- **Own references.** The first four need no stored image. `traced-shadows` can't catch an atlas gone wrong, since both views trace only where the atlas is unsure; `shadow-atlas` can.
- **The furnace.** `scripts/test-assets/furnace.ps1` writes a closed cube of emitting diffuse walls, where the radiance is Le / (1 - a) everywhere (+1 stop at a = 0.5). The check renders it from its centre, linearly, in a black environment (without one, the reference's stand-in for the indirect light is the sky's, which reaches through the walls: the clouds moved it), and holds the ratio to the emission alone at what the renderer gives, `--expect-ratio 1.020`, near the walls' +1.03: some light is still missing, and the check tightens as that improves.
- **Ray queries.** Both trace paths answer the same rays, so the images agree within noise. Skipped on KosmicKrisp, with `SPEEDO_RAY_QUERY=0`, on Metal unless `SPEEDO_RAY_QUERY=1` (Metal's ray tracing restarts the gpu now and then), and when the log shows no ray query structures.
- **Sea stability.** One run with the time stopped and upscaling off, whose last frames (`SPEEDO_CAPTURE_COUNT`, one more than the 4 frame slots) differ by their noise alone; each pair is compared. It holds what a driver miscompiling the sea's loops broke: the foam and the tiling wrong in 8-pixel blocks, flickering over the frame slots (docs/notes/core.md, "Shader loops").
- **Research checks.** They run in the conditions of the scene's `conversion.yaml` against the set's reference, scaled with `--fit`, and measure the renderer's approximation, held where it is rather than at zero (docs/research-scenes-plan.md).

`assettest.ps1` covers what needs no frames: importer decodes, the BVH against brute force, lens prescriptions, and with `-Client` validated client runs of each model.

## scripts/researchcompare.ps1

`scripts/researchcompare.ps1 -Preset <preset> [-Work <dir>]` renders each scene of the glTF research set as the client opens it, in the conditions of its `conversion.yaml` (docs/research-scenes-plan.md), headless, at the reference's size with the file's first camera, the camera's own effects off. It measures each capture against the reference with `imagecompare` and writes a sheet of the two and their differences per scene, an overview of every pair and a table of the measures, the scenes most unlike their references first, under `-Review` (default `temp/review/research`). It passes or fails nothing: it maps what the renderer approximates, where `visualtest.ps1`'s research checks hold it. Use it to see the research set's state after a change to lighting or materials.

- `-Only <scenes>` renders those alone; `-Kind core` renders the files without the material extensions (default `extended`); `-Units <scene=unit>` gives a scene's unit where it is not meters.
- `-Set <name=value>` adds variables to every run, for an experiment; `-Validate` loads the validation layer.
- `-GlassSet <name=value>` adds variables to the runs of the scenes with glass (by default `SPEEDO_GLASS_SURFACE_COUNT=15`, both metal bounce counts 3 and `SPEEDO_GLASS_REFLECTIONS=1`: the references' look rather than the defaults' cost); `-GlassSet ''` leaves them at the defaults, and `-Set` wins over it.
- `-Frames` (default 300) and `-TimeoutSeconds` (default 900) bound a run; `-Jobs` (default 4) clients run at once, each with its own user directory under `-Work`.
- `-Timings` times each scene after the captures, one client at a time, at `-TimingSize` (default 2560x1440) for `-TimingFrames` frames: the frame time and the costliest passes' gpu times, in the table and the overview. Not with `-Validate`.
- `-Archive <dir>` keeps each capture as `<dir>/<scene>.jpg` (quality 92) with `measures.md` beside them (both log differences, the light's ratio, the mean difference, frame times and costliest passes, under a line naming the operating system, graphics api, gpu (`-Device`, else the system's name of it) and how rays were traced): a platform's and backend's set under `docs/research-scenes/captures/<platform>-<api>` (`macos-metal`, `windows-vulkan`, `linux-vulkan`, ...).
- `-Chart <path>` (with `-Archive`) then makes the chart of every platform's set in the archive's folder, this run's among them, with `scripts/researchchart.ps1 -Preset <preset> [-Captures <dir>] [-Chart <path>]` (which also runs by itself, from the sets in the checkout): for people, each scene's reference (its renderer named) and then every platform's capture side by side, each labelled with how much brighter or darker it is and its frame time, two scenes a row, the most unlike their references first by the mean over the platforms, under a line per platform saying what made its set. Beside it, `<path>` with `.md` holds every platform's measures in one table (blurred difference, light, frame time) with a link to each platform's own: `docs/research-scenes/overview.jpg` and `overview.md`, by which the plan tracks its progress.
- `-Reuse` runs no client: it measures, sheets and archives what `-Work` holds from an earlier run. `-KeepCaptures` captures only the scenes without a capture in `-Work` (from an earlier run, or put there at the reference's size) and still times every scene.
- The images are made by `imagesheet` (docs/notes/layering.md, "Tools"), so the script runs on every platform.

## The quick tier's A/B check

The quick tier's client runs can each save their last frame (`scripts/assettest.ps1 -Captures <dir>`), pinned as `visualtest.ps1` pins its runs but without settling: `SPEEDO_REPEATABLE=1`, the date, time and place, a fixed time step, the animations paused half a second in (`SPEEDO_ANIMATION_TIME=0.5`: played, an animated model's pose differed now and then), a manual exposure, the pinhole lens, no grain, motion blur or glare, no ui, at `-CaptureSize` (480x270), the exit's 30 frames. `scripts/quickcompare.ps1` compares each capture with the reference of its run's label, `resources/test-references/quick/<platform>/<label>.png` (one set per platform, the label naming the graphics api), by the blurred mean |log2| luminance difference and the share of the pixels past 16 levels, lists those that differ with sheets of the reference, the capture and their difference, and counts the new runs and the references with no capture (but the warm-up's, which `assettest.ps1` runs only with clients side by side). `-Update` makes the captures the references, after a change meant to change the pictures and reviewed. The references are Git LFS's (`.gitattributes`; docs/notes/build.md, "Large files"). Thresholds are set from the noise between two runs of the same build.

## CI

Each platform's job runs `visualtest.ps1 -Validate -Jobs 1` on lavapipe, mesa's cpu Vulkan driver (one client at a time: a cpu driver's client takes every core). A Windows job on D3D12 under WARP runs `traced-shadows`, `shadow-atlas`, `emitters` and `ray-queries`. The macOS job runs none on Metal: the runner's gpu has no Metal 4, so its Metal step compiles the shaders to MSL alone (rhitest's `compile`, `shaderprecompile`), not blocking. Two Linux jobs run `visualtest.ps1` on the `sanitize` and `tsan` presets on lavapipe, without `-Validate` and skipping `research-cornell-box` and `furnace` (over an hour each under a sanitizer), not blocking. Details: docs/notes/build.md, "CI".

## Open steps

- **Auto exposure repeatability.** Auto exposure meters differently between runs even with `SPEEDO_REPEATABLE=1`, probably from the histogram read back from whichever frame the gpu has finished, and the adaptation's time.
- **Small differences left** in the indirect lighting on lavapipe and KosmicKrisp, not understood; tolerances absorb them.
- **The indirect lighting against a real reference**: a progressive path tracer as a debug view, validated against known answers, then compared by the blurred log difference and the share of the image off by more than a stop. Whether references are rendered in the run or stored depends on their cost on lavapipe.
- **Golden images** on lavapipe in CI, starting with the lighting free debug views: the quick tier's A/B check (above) has the references' storage (Git LFS) and the update mode, a set per platform.
- **More known answers**: a white furnace, a grey card, the sun's direction against an almanac, a lens grid through the renderer.
- **FLIP** as a perceptual measure, if it can come in as a port.
- **CI additions**: synchronization validation, more models, the client on Metal once a runner's gpu has Metal 4. No CI time budget is set yet.
