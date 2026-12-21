# speedo

[![CI](https://github.com/djohansson/speedo/actions/workflows/ci.yml/badge.svg)](https://github.com/djohansson/speedo/actions/workflows/ci.yml)

<!-- a platform's badge takes .github/workflows/ci.yml's job by its name (its builds and checks), a backend's the check run of its visual checks on that platform, on the cpu driver named; Metal's of its compile checks alone (the macOS runner's gpu has no Metal 4: see "CI" in docs/notes/build.md) -->

| Platform | Backends |
| --- | --- |
| [![macOS arm64](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=macOS%20arm64&label=macOS%20arm64)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) | [![Vulkan · lavapipe](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=Vulkan%20%28macOS%20arm64%29&label=Vulkan%20%C2%B7%20lavapipe)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) [![Metal · compile](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=Metal%20%28macOS%20arm64%29&label=Metal%20%C2%B7%20compile)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) |
| [![Windows x64](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=Windows%20x64&label=Windows%20x64)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) | [![Vulkan · lavapipe](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=Vulkan%20%28Windows%20x64%29&label=Vulkan%20%C2%B7%20lavapipe)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) [![D3D12 · WARP](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=D3D12%20%28Windows%20x64%29&label=D3D12%20%C2%B7%20WARP)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) |
| [![Linux x64](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=Linux%20x64&label=Linux%20x64)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) | [![Vulkan · lavapipe](https://img.shields.io/github/check-runs/djohansson/speedo/master?nameFilter=Vulkan%20%28Linux%20x64%29&label=Vulkan%20%C2%B7%20lavapipe)](https://github.com/djohansson/speedo/actions/workflows/ci.yml?query=branch%3Amaster) |

![Water poured into a glass, splashing among ice cubes on a dark table, the glass, water and ice refracting the lit backdrop](docs/screenshots/glass-of-water.jpg)

speedo is a real-time renderer that produces physically based images at interactive frame rates. It runs on macOS 27 (Apple silicon), Windows (x64) and Linux (x64), on Vulkan, Metal and D3D12, and is built with the same LLVM toolchain and libc++ on all three. It traces rays with the GPU's ray tracing hardware where there is some, and in software on the GPU otherwise, with the same features either way. For automated tests it can also run without a window, even on a CPU-based Vulkan driver, which is how CI tests every push.

<!-- one row, the same height: each image's width in proportion to its aspect ratio (1.90, 1.78, 1.78, 1.00) -->
<p align="center">
  <a href="docs/screenshots/classroom2.jpg"><img src="docs/screenshots/classroom2.jpg" width="28.5%" alt="An old classroom in low sun through venetian blinds: wooden desks, a blackboard, globe lamps and warm light across the floor"></a>
  <a href="docs/screenshots/spaceship.jpg"><img src="docs/screenshots/spaceship.jpg" width="26.7%" alt="A chrome retro spaceship with a glass dome cockpit on a dark floor, its red interior lights seen through the dome"></a>
  <a href="docs/screenshots/pontiac-gto.jpg"><img src="docs/screenshots/pontiac-gto.jpg" width="26.7%" alt="A dark green Pontiac GTO with chrome trim and whitewall tyres on a grey studio floor"></a>
  <a href="docs/screenshots/bathroom.jpg"><img src="docs/screenshots/bathroom.jpg" width="15%" alt="A bright bathroom: a bathtub by a window with blinds, a wooden vanity with stone basins, a mirror and chrome bulb lamps"></a>
</p>

*Five scenes of the [glTF research set](https://github.com/ErfanMo77/gltf-research-scenes) (CC0): glass-of-water (top), classroom2, spaceship, pontiac-gto and bathroom, each from its own camera in the lighting its file describes, with hardware ray tracing, indirect lighting and ray traced shadows, reflections and refractions.*

<!-- The Windows set's captures, copied as they are from docs/research-scenes/captures/windows-vulkan (its measures.md says what made them): researchcompare.ps1 -Archive on Windows, the profile client on Vulkan with hardware ray queries (an RTX 4070 Ti SUPER), each scene as the client opens it (the file's camera, its conversion.yaml's environment and exposure, PBR Neutral) at its reference render's size (1280x720; classroom2 1920x1009, bathroom 1024x1024), 300 frames, the camera's own effects off, the scenes with glass at the script's glass set; JPEG quality 92: pwsh scripts/researchcompare.ps1 -Preset x64-windows-clang-profile -Timings -Archive docs/research-scenes/captures/windows-vulkan -Chart docs/research-scenes/overview.jpg, then copy docs/research-scenes/captures/windows-vulkan/<scene>.jpg to docs/screenshots/<scene>.jpg. -->

Every scene of the set against its path traced reference, every platform's render side by side: [the chart](docs/research-scenes/overview.jpg) and [its measures](docs/research-scenes/overview.md) (docs/research-scenes-plan.md), made from each platform's captures and measures: [Windows, Vulkan](docs/research-scenes/captures/windows-vulkan/measures.md) and [macOS, Metal](docs/research-scenes/captures/macos-metal/measures.md).

## Features

- **Assets:** glTF 2.0 with the `KHR_materials_*` extensions the Khronos samples use, material variants, Draco and meshopt compression, KTX2/Basis and WebP textures, skinning, morph targets and `KHR_animation_pointer`; Wavefront OBJ; zip archives; HDR panoramas. [assets](docs/notes/assets.md)
- **Lighting:** physically based materials, clustered lights, a cached shadow atlas, and emissive surfaces as area lights, sampled through a light BVH with resampled importance sampling. [rendering](docs/notes/rendering.md)
- **Indirect lighting:** a final gather of rays from each pixel's own surface, resampled over frames and across neighbouring pixels as ReSTIR GI does, accumulated over frames before a filter guided by the last frames' light, so the light stays on its side of an edge across a surface, and with a history that follows what moves. What a ray hits gives the light of irradiance probes over a voxel clipmap with a surface cache. A traced reflection's or refraction's hit that the view shows takes the light the gather found at that pixel. A path traced reference view, checked against Blender's Cycles, is what it is measured against. [indirect lighting](docs/notes/indirect-lighting.md)
- **Ray tracing:** soft shadows, glossy reflections, refraction through glass and caustics. Rays are traced with hardware ray queries where the device has them, or in software through BVHs on the GPU; every ray traced feature works either way, with smaller budgets in software. One quality setting (low, medium or high) sets the upscaling and the detail of the indirect lighting, the fog and the clouds together; by default it is the device's, high with ray queries and low in software. Both choices can be changed while the client runs. On macOS software tracing is the default, as Metal's ray tracing can restart the GPU. [rendering](docs/notes/rendering.md)
- **Rendering:** a frame graph whose passes are recorded on several threads at once (on Vulkan and Metal), a visibility buffer, GPU culling with two-phase occlusion, order independent transparency, transmission, subsurface scattering, reversed depth, and up to four views in split screen. [rendering](docs/notes/rendering.md)
- **Camera:** physical exposure with auto exposure, lens models with vignetting, aberrations, distortion and glare (including anamorphic lenses), depth of field, motion blur, film grain, and temporal upscaling with a port of AMD FSR 3.1, from native resolution down to a third of the output's size each way. [rendering](docs/notes/rendering.md)
- **Sky:** a physical atmosphere, the sun, moon and stars positioned by date and time of day, which advances by default, aerial perspective, volumetric fog under any environment, lit by the sun, the model's lights and its emissive surfaces, with optional banks of low fog drifting in the wind, and a layer of clouds that drift with the wind and slowly change shape, their bases at varied heights, lit as their path traced reference is; they shadow the ground, the fog and the air's light shafts, and light the scene through the sky. [sky](docs/notes/sky.md)
- **Engine:** a task-based executor; Vulkan 1.4 on all platforms, Metal on macOS and D3D12 on Windows, behind one rendering hardware interface, whose compute passes can run on a queue of their own beside the graphics work (async compute, by default: the indirect lighting's and the traced shadows' on Apple's gpus, the clouds' on the others'); shaders in Slang, compiled in parallel worker processes, cached, and reloaded while the client runs; crash reports with GPU breadcrumbs; a headless mode. [core](docs/notes/core.md), [layering](docs/notes/layering.md), [rhi](docs/notes/rhi.md)
- **Testing:** importer checks against reference decodes, the client run over the test sets under graphics API validation, and image checks against references, known answers and path traced renders, run by CI on every push. [visual testing](docs/visual-testing-plan.md), [assets](docs/notes/assets.md)

## Installing

Each GitHub release has an installer per platform with its sha256: a `.dmg` for macOS, an `.msi` for Windows x64 (AVX2), and an AppImage for Linux x64 (AVX2, glibc 2.43 or newer, as on Ubuntu 26.04). The `.dmg` needs macOS 27 or later, and so a Mac with Apple silicon (M1 or later, or the MacBook Neo): Speedo draws with Metal 4, through Metal or through Vulkan on Metal, and every Mac that runs macOS 27 has it, but not a macOS virtual machine, whose GPU lacks it. On a computer whose GPU or driver can't run Speedo, it says what is missing when it starts, and quits. The installers are not signed yet: on macOS use System Settings > Privacy & Security > Open Anyway (or `xattr -dr com.apple.quarantine /Applications/Speedo.app`), on Windows SmartScreen's More info > Run anyway. The first launch offers to download the test models. Installed clients ship precompiled shaders and no shader compiler; on macOS the Vulkan driver is bundled.

## Using the client

- **File > Open...** opens models, zip archives, panoramas and images from a file browser with thumbnails and previews, one file or several side by side.
- **Navigation:** drag with the left mouse button to look around, `W`/`A`/`S`/`D` to move, the scroll wheel to change the speed. `Alt+Enter` toggles fullscreen.
- **The interface** fades when not in use; move the mouse to the top of the window to bring back the menu bar.
- **View** holds the settings: layout, presentation, scene, animation, environment and time of day, units, the cameras and lens, the lights, the quality, the rendering features (with the Ray Tracing and Global Illumination windows), tonemapping, upscaling, debug views and statistics.
- **Edit > Copy Scene** (`Ctrl/Cmd+Shift+C`) copies the camera and every changed setting as environment variables, which start the client in the same state; Paste Scene applies them to a running client. Use it to report what you see.
- **Edit > Record Camera Path** (`Ctrl/Cmd+Shift+R`) records the camera's pose every frame, into the user folder's `camera-paths`, until pressed again; `SPEEDO_CAMERA_PATH=@<file>` replays it a pose a frame, to see or measure the same move again.

## Building from source

### 1. Set up the machine

Run the bootstrap script for your platform from the repository root:

| Platform | Command |
|----------|---------|
| macOS    | `./setup_osx.sh` |
| Linux    | `./setup_linux.sh` |
| Windows  | `setup_windows.bat` |

The bootstrap script installs PowerShell 7.5+ if needed and runs `setup.ps1`. Setup installs the platform SDK the toolchain builds against (the Xcode Command Line Tools, Visual Studio's C++ build tools and the Windows SDK, or `build-essential`), CMake and a few packages, the pinned vcpkg release, and every dependency, including the LLVM toolchain, from the project's public binary cache. A package the cache lacks is built locally. The repository's large files (images, models, fonts) are Git LFS objects in the same bucket: setup installs Git LFS's filters in the clone and fetches them, so a clone that hasn't run setup has pointer files in their place. It also generates `CMakeUserPresets.json` and the VS Code launch and task configurations. Re-run it after OS or SDK updates. See [build](docs/notes/build.md).

### 2. Configure and build

Build directories come from presets named `<triplet>-<config>`, e.g. `arm64-osx-clang-profile`, `x64-windows-clang-profile` or `x64-linux-clang-profile`:

| Config    | Use |
|-----------|-----|
| `debug`   | Debugging, with graphics API validation and asserts. Slow. |
| `profile` | Optimized, with Tracy, GPU pass timings and asserts. The default for development and testing. |
| `release` | Optimized, without profiling. What the installers ship. |
| `sanitize` | `profile` with AddressSanitizer and UndefinedBehaviorSanitizer (macOS and Linux). |
| `tsan`    | `profile` with ThreadSanitizer (macOS and Linux). |

```sh
cmake --preset arm64-osx-clang-profile && cmake --build build/arm64-osx-clang-profile
```

Always configure with `cmake --preset <name>` before building: the presets carry the toolchain environment that the dependencies' hashes depend on, and a configure without it stops with an error. In VS Code, CMake Tools picks up the presets and the generated launch configurations start the client, the server or Tracy. Builds use FASTBuild with a shared object cache, and target a fixed CPU baseline (Apple M1, x86-64-v3) so that builds are portable between machines.

### 3. Run the client

Run `client` from the repository root, where it finds `resources/`:

```sh
./build/arm64-osx-clang-profile/client
```

| Option | Default |
|--------|---------|
| `-r <dir>`: resource directory (fonts, shaders, test assets) | `resources/` |
| `-u <dir>`: user profile directory (settings, the import, shader and driver caches, logs) | `.speedo/` from a checkout; an installed client's is in the system's user data directory |

The default graphics API is Vulkan on Windows and Linux and Metal on macOS; `SPEEDO_GRAPHICS_API=vulkan|metal|d3d12` selects another, and File > About Speedo... shows the one in use. From a checkout, shaders are compiled at startup in worker processes and cached; later launches start in seconds.

For Vulkan on macOS, point the loader at the KosmicKrisp driver that setup installs:

```sh
export VK_DRIVER_FILES=$(ls $PWD/install/*/share/vulkan/icd.d/kosmickrisp_mesa_icd.*.json | head -1)
```

On Windows and Linux Vulkan uses the system's driver. To render on the CPU, select lavapipe the same way (`install/<host triplet>/share/vulkan/icd.d/lvp_icd.*.json`). For a debug build from a shell, set `VK_LAYER_PATH=$PWD/install/<triplet>/share/vulkan/explicit_layer.d` to find the validation layers; the VS Code launch configurations do this. `SPEEDO_HEADLESS=1` runs without a window, rendering into an image that `SPEEDO_CAPTURE` saves.

### Programs

All built into the preset's build directory and run from the repository root:

| Program | Purpose |
|---------|---------|
| `client` | The viewer: one to four views of the scene and tools to inspect it. |
| `server` | A companion process the client talks to over ZeroMQ; the start of a distributed task system. |
| `assettest` | Imports models, images and environments and checks the results, the BVHs and the lens prescriptions. |
| `rhitest` | Checks each graphics backend's compute, images, draws and blits against each other. |
| `imagecompare` | Compares a capture with a reference; what the visual checks pass or fail by. |
| `imagesheet` | Measures and converts images, and composes them into the scripts' review sheets and charts. |
| `convergence` | Measures how long a still view's lighting takes to settle, from a series of captures. |
| `filebench`, `taskbench`, `neuralbench` | Benchmarks of file reading and importing, the task system, and a neural radiance cache's compute. |
| `shaderprecompile` | Compiles every shader variant into the precompiled sets the installers ship. |
| `shadercompileworker` | The worker process the shader compiler runs compiles in. |

## Testing

The test sets (Morgan McGuire's Computer Graphics Archive, Khronos glTF-Sample-Assets and glTF-Sample-Environments, and the glTF research scenes) are downloaded by `scripts/fetch-test-assets.ps1` into `resources/test-assets/`, pinned and checksummed. `scripts/assettest.ps1` runs `assettest` over them and, with `-Client`, opens each model in the client on each of the platform's graphics APIs, failing on load errors, asserts and validation messages:

```sh
pwsh -Command '$p = & scripts/fetch-test-assets.ps1 -Quick; & scripts/assettest.ps1 -Preset arm64-osx-clang-profile -Client -Validate -Headless -Work <work dir> @p'
```

`-Quick` selects a model or two per feature; without it, the full sets. `scripts/quickcompare.ps1 -Preset <preset> -Captures <work dir>/captures` then compares the quick set's captures with the platform's references in `resources/test-references`. `scripts/visualtest.ps1 -Preset <preset>` renders scenes repeatably and compares them with `imagecompare` against references, known answers and path traced renders. See [visual testing](docs/visual-testing-plan.md) and [assets](docs/notes/assets.md).

CI runs on every push to `master` and on pull requests, on GitHub's hosted runners without GPUs: each platform builds the debug, profile and release configurations and runs the importer checks and the visual checks, on lavapipe (Vulkan) and WARP (D3D12); on Metal, the shaders are compiled alone, as the macOS runner's GPU has no Metal 4. Linux also builds the `sanitize` and `tsan` presets and runs the visual checks under them. See [build](docs/notes/build.md) ("CI").

[Environment variables](docs/environment-variables.md) start the client in a known state (model, camera, settings, a capture and an exit) and control the renderer's tuning and diagnostics.

## Profiling

Debug and profile builds are instrumented with [Tracy](https://github.com/wolfpld/tracy). Start the profiler from `install/<triplet>/tools/tracy/` or its VS Code launch configuration, then the client. GPU passes appear as zones, from the same timestamps as View > Statistics. `SPEEDO_GPU_TIMINGS=1` prints at exit the median frame time, the draw thread's share of it by phase and each GPU pass's median, and with `SPEEDO_FRAME_TIME_SERIES=1` the frame time over the run. See [performance](docs/performance-plan.md).

## Releasing

`scripts/release.ps1 -Bump patch|minor|major` (or `-Version <x.y.z>`) raises the version in `src/version.h`, commits it and tags `v<version>` on a clean `master`; `-Push` pushes both. The tag starts the release workflow, which builds and packages Windows and Linux and attaches the installers to a draft release, published by hand; macOS's is made on a Mac whose GPU has Metal 4 (`scripts/release-package.ps1 -Tag v<version>`), which attaches it to the same draft. `scripts/package.ps1` builds the local platform's installer from a release build. See [build](docs/notes/build.md) ("Releases").

## Documentation

| Document | Contents |
|----------|----------|
| [docs/notes/](docs/notes/) | The subsystems: [core](docs/notes/core.md), [layering](docs/notes/layering.md), [rhi](docs/notes/rhi.md), [rendering](docs/notes/rendering.md), [indirect lighting](docs/notes/indirect-lighting.md), [sky](docs/notes/sky.md), [assets](docs/notes/assets.md), [build](docs/notes/build.md). |
| [docs/environment-variables.md](docs/environment-variables.md) | Every environment variable the client, scripts and build read. |
| [docs/visual-testing-plan.md](docs/visual-testing-plan.md) | How the rendered images are checked. |
| [docs/performance-plan.md](docs/performance-plan.md) | How frame times and the lighting's convergence are measured. |
| [docs/backlog.md](docs/backlog.md) | Open work. |
| `docs/*-plan.md` | Plans for larger pieces of work: the [backends](docs/backends-plan.md) (Metal 4, async compute), the [queues](docs/queue-submit-plan.md) (submits without a frame's lock, parallel recording), [shader compilation](docs/shader-compile-plan.md), the [world cache](docs/world-cache-plan.md), the [research scenes](docs/research-scenes-plan.md) and [their review](docs/research-scenes-review-plan.md), [volumetrics](docs/volumetrics-plan.md), [ReGIR](docs/regir-plan.md), [per-view cameras](docs/per-view-camera-plan.md). |
| [docs/research-scenes/overview.md](docs/research-scenes/overview.md) | The glTF research scenes against their path traced references, every platform side by side ([the chart](docs/research-scenes/overview.jpg), made from each platform's captures under [docs/research-scenes/captures](docs/research-scenes/captures)). |
| [CLAUDE.md](CLAUDE.md) | Conventions and workflow rules for contributors and AI agents. |

## Repository layout

| Path | Contents |
|------|----------|
| `src/core` | Task executor, memory pools, files, math, the application base. |
| `src/platform` | Windows (and headless), presentation, imgui's platform side. |
| `src/rhi` | The rendering hardware interface over Vulkan, Metal and D3D12. |
| `src/gfx` | Importers, scene, renderer, frame graph and the Slang shaders. |
| `src/client`, `src/server` | The two applications. |
| `src/tools` | Test tools, benchmarks, the shader tools, and Metal repros (`src/tools/macos`). |
| `scripts/` | Setup, test, asset, cache, packaging and release scripts (PowerShell), CMake toolchains and vcpkg triplets. |
| `.github/workflows/` | CI, and the release workflow on `v*` tags. |
| `ports/` | vcpkg overlay ports: patched dependencies, mesa's Vulkan drivers, FASTBuild's cache plugin. |
| `resources/` | Fonts, icons, the test assets' manifests and hand-made test models, and the reference captures of the quick tier's visual A/B check, per platform (`resources/test-references/`); downloaded test assets go here. |
| `docs/` | The subsystem notes, plans, the environment variables and the screenshots. |
