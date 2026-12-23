# Layering: the platform, the file browser, the ImGui renderer and the shaders

This note describes how the layers (core, platform, rhi, gfx, client) divide the work, beyond CLAUDE.md's map: each layer's role (the window system, rhi, gfx, the client's frame loop, graphics api choice and server stub), then the subsystems: presentation and headless mode, the file browser and thumbnails, the ImGui renderer, the shader module, how shaders and pipelines are compiled, cached and shipped without stalling the frame, and the tools. rhi's internals are in rhi.md.

## Contents

- [Layering: core ← platform ← rhi ← gfx ← client](#layering-core--platform--rhi--gfx--client)
  - [world](#world)
  - [asset](#asset)
  - [The platform](#the-platform)
  - [rhi](#rhi)
  - [gfx](#gfx)
  - [client](#client)
- [The subsystems](#the-subsystems)
  - [Fullscreen and presentation](#fullscreen-and-presentation)
  - [Headless](#headless)
  - [The file browser](#the-file-browser)
  - [Thumbnails and the preview](#thumbnails-and-the-preview)
  - [ImGui's renderer](#imguis-renderer)
  - [Shaders](#shaders)
  - [The shaders compile in the background](#the-shaders-compile-in-the-background)
  - [The shader compiler library and precompiled shaders](#the-shader-compiler-library-and-precompiled-shaders)
  - [Pipelines made without waiting](#pipelines-made-without-waiting)
  - [Tools](#tools)
  - [Tests](#tests)
  - [shadercheck.ps1](#shadercheckps1)

## Layering: core ← platform ← rhi ← gfx ← client

### world

`world` is what the server and the client simulate alike (docs/ocean-plan.md, step 10): the weather (`world/weather.h`) and the sea's waves (`world/ocean.h`: the sea state, its spectrum's parameters and statistics). It sits on core and asset, compiled once (no graphics api), and is the same to the bit on every platform (core's math). gfx links it and draws it; the server is to link it without gfx. Its shared slang (`src/world/shaders`: `sea.h`'s `OceanWaves`, `waves.h`'s pure functions, declared with asset's `shared.h`) is the gpu's too: gfx's shaders include it by its path from `src` (`<world/shaders/sea.h>`, see "Shaders").

Its rigid bodies (`world/physics.h`: `world::physics::Simulation`, static, kinematic or dynamic, floating or not) are described as asset describes a model's (`asset/physics.h`, glTF's `KHR_physics_rigid_bodies`), whether read from a file or made in code: every shape of the extension (a compound where a body has several colliders), the file's mass, center, inertia, velocities and gravity factor, and each collider's material, combined in a contact by the extension's precedence (`asset::physics::Combined`; the leaf shapes' user data index the body's materials, which its user data points to). What the extension leaves to the simulation `physics.h` lists: a mass left out is the colliders' volume at water's density, the friction is the dynamic one, a dynamic body's triangles are their convex hull, a bounded plane is a thin box and an unbounded one a half space (not on a dynamic body: `Add` fails), and round shapes take Jolt's valid scale. Joints (`Join`) hold their frames within their limits; only a distance between the frames is simulated yet (one limit on all three linear axes, hard or a spring past it: Jolt's distance constraint), any other is refused with why. The bodies a joint joins don't collide with each other unless it says so (a contact listener rejects their pairs). They are Jolt Physics behind one file (`world/physics.cpp`, linked privately, glm at its boundary), built with its cross-platform determinism by the triplets: the same steps give the same bodies to the bit on every platform and whatever the thread count. Its process-wide state (malloc as its allocator, which is mimalloc, its factory and types, its trace printed) is registered by the first simulation, before anything of Jolt's is allocated. Its jobs are tasks on the executor (`ExecutorJobSystem`): its barriers' waiting thread runs every job of the barrier that can run, and waits only while the rest run elsewhere, never for a job no thread has taken; a job it ran itself leaves its task queued, so each step joins its tasks before it returns (the jobs' list goes with the simulation). Jolt is built without rtti, so `physics.cpp` is too (it derives from Jolt's `JobSystemWithBarrier`). Its capacities fail hard: the bodies it was made for, and a step's body pairs and contacts (8 a body each). A floating body takes the water's heights at its footprint's corners and middle, through the caller's `WaterHeights` (world's sea, or still water), and Jolt's buoyancy and drag on the plane through them. Jolt's drag is quadratic in the speed and left a floating body bobbing for half a minute, where a heaving body sends out waves that damp it linearly: its heave takes a fifth of the critical damping (`kHeaveDampingRatio`, within the tenth to a third a heaving box radiates), 2 sqrt(k m) with the water's spring rho g A by its footprint's area, against its speed along the water's normal from before the step's buoyancy (whose impulse holds the lift to come against gravity, which damping it would take away: the body would float low), implicit in the step. What floats never sleeps, since the water moves it. assettest's `physics` check runs it alone: a box of half the water's density floating half under still water (the middle of its last swings) and still within a centimeter after 5 s, a ball dropped onto a box on a floor resting on it, the same to the bit twice, and the drop's fingerprint for comparing platforms; each of the extension's shapes dropped onto a floor (an unbounded plane, triangles, a bounded plane), resting where it should, a kinematic ball moving and a weightless one staying; and the combining's precedence.

A scene's bodies are stepped by number (`world/bodies.h`: `world::Bodies`), the boundary the server is to run unchanged (docs/ocean-plan.md, step 11): its inputs are what a server has too (the model's bodies as asset reads them, the model's frame: its meters a unit, its sea's level and its floor, a still plane, where it stands on one, the sea's waves, the scene's time), its output a snapshot a step (each body's place, turn and velocities in the model's units), which is all the client is to draw. It runs in meters with the sea's level at 0, at 60 steps a second in the scene's time (step n's snapshot is the bodies at n sixtieths of a second), the cpu sea at 128 texels (its heights 6 cm rms off the full surface's, a surface in 1.5 ms, which a step with the sea takes) under what floats: every dynamic body where there is a sea. A jump in the time of a second or more, ahead or back, puts the bodies at rest again there rather than stepping to it; a body that can't be simulated is left out (`GetErrors`), and a joint that can't be or that joins a body left out. assettest's `physics` check: a box of half the water's density riding the default sea (its middle within half its height of the water under it), the snapshots the last two steps', the same to the bit stepped again, a jump resetting them, a box in centimeters resting in centimeters on the frame's floor, and a ball in centimeters hanging on a line of 200 cm.

gfx's scene draws them (`Scene::Impl::InternalStepBodies`): a task on the executor builds them for the installed model and steps them to the scene's sea time, a task at a time, never on the draw thread. Their frame is the Meters per Unit and Sea Level settings'; on the ocean they float on the waves the settings ask for, on the ground plane they stand on it, and with neither under the model they stay where the file puts them. The draw thread copies the last two snapshots once a task is done and places the bodies' nodes a step behind the sea time, between them (`asset::ScenePlacement` through `Model::Animate`), which the model's stillness compares too: the server's snapshots are to arrive as these do. A change of the model, its frame or the waves builds them again, at rest. A pose's moment (`Scene::AskMoment`: Copy Scene writes where the moving bodies are, `SPEEDO_BODIES`) builds them at rest at its places, and so does a repeatable capture's restart at the places they started from (`Scene::RestartSequences`, with the scene's time, the time of day and the wind's shift as they started), so that its frames are the same in every run. Where the frames' length is fixed (`SPEEDO_TIME_FRAME_SECONDS`) the draw thread steps them itself, so that a frame draws the step its time asks for (it waits for no task: a frame's recording may hold every thread); with the time standing still (`SPEEDO_TIME_SPEED=0`, the tests') nothing steps, and they are where the file (or the pose) puts them. Not yet: the model's bounds don't follow its bodies, and a body's node that an animation moves too goes where the body puts it.

### asset

`asset` is the importers and what they make (docs/ocean-plan.md, step 10). The models': `mesh::Import` dispatches on the extension to glTF (`gltf::Import`, cgltf) and OBJ (`obj::Import`, tinyobjloader), which make one `mesh::Mesh` with its materials (their textures as `TextureRef`s, files the images are decoded from), nodes and animations (`SceneAnimationData`, evaluated by `asset/sceneanimation.h`), lights, cameras and rigid bodies (`asset/physics.h`, from glTF's `KHR_physics_rigid_bodies`, for world's simulation); `mesh::Chunk` cuts it for culling and `mesh::ImportVersion` names the importers' versions for the caches. The images' too: `image::Import` (`asset/imageimport.h`) decodes a file (stb_image, libwebp, libktx), filters its mips and compresses them in its own block formats (`image::Format`), and `environment::Import` (`asset/environment.h`) reads an environment's panorama, each with what its caches' keys take (`image::ImportParams`, `environment::ImportVersion`). It sits on core alone, compiled once (no graphics api), so that the server reads a model as the client does; world builds on it. It says how geometry is drawn and textures sampled in its own vocabulary (`asset/vocabulary.h`), whose values are rhi's; its slang (`src/asset/shaders`: `shared.h`'s field macros, which world's and gfx's structs are declared with too, and `vertex.h`'s vertices) is the gpu's too, which world's and gfx's shaders include by its path from `src` (`<asset/shaders/shared.h>`). gfx names asset's types as its own and converts its vocabulary to rhi's in `gfx/asset.h` (the image formats in `gfx/texture.cpp`), uploads the images and prefilters the panorama on the gpu, and writes the instances' transforms for the gpu (`ModelInstance`). The header only libraries' implementations are compiled in `asset/libraries.cpp`.

### The platform

`platform` is the window system and the only code that calls glfw (`platform/glfw.cpp`). Its interface knows nothing of graphics, and the server does not link it.

- `platform::Window` holds a native handle and `WindowState`; `platform/capi.h` has the handle types and the C entry points `main.c` calls (`PlatformInit`, `PlatformWaitEvents`, `PlatformWakeMain`, `PlatformTerminate`, `PlatformCreateVulkanSurface`). Callbacks translate glfw's input into core's vocabulary (`core/capi.h`), so nothing above platform includes glfw.
- `platform::WindowedApplication` makes the window, runs `mainCalls` on the main thread, wakes the loop on `RequestExit`, and handles window changes.
- `platform::ShowErrorDialog` (`platform/dialog.h`) shows the system's modal alert, a CFUserNotification on macOS and a message box on Windows; Linux has none (glfw offers none), so the caller's printed message stands alone. The client shows rhi's unsupported device message with it (docs/notes/rhi.md, "A device that can't run a backend").
- `platform::ImGuiLayer` owns imgui's context, fonts and style, builds frames on the ui thread (`BeginFrame`, `Fade`, `EndFrame`) and keeps a triple buffer of draw data for the draw thread (`TakeFrame`). `platform::imgui` is the glfw backend side; its input callbacks run on the main thread and take a mutex that `NewFrame` holds until `ImGui::NewFrame` is done, since imgui's input queue is not thread safe.

### rhi

`rhi` is the graphics backend abstraction, templated on `GraphicsApi`. It must not include `gfx`, know the application, or hold code of a library above the graphics api. Its objects find their instance and devices through `rhi::GetRHI<G>()`. The RHI is made for a window the platform already made and keeps a swapchain per window.

- The public API speaks `rhi/vocabulary.h` (`Format`, `ImageLayout`, `PipelineStage`, `Extent2d`, ...), converted at the backend boundary with `rhi::vk::ToVk`/`FromVk` (`rhi/vulkan/convert.h`). Add a neutral value and its conversion rather than exposing a Vulkan type.
- The backend's type aliases (`DescriptorType<G>`, ...) are in the global namespace, each naming a member of `BackendTypes<G>`, which a backend specializes (`rhi/vulkan/types.inl`). A neutral rhi type of the same name is ambiguous under `using namespace rhi`: pick another name, or qualify.

### gfx

`gfx` is everything above rhi: `Model`, cameras and `Views`, the renderer and frame graph, `gfx::Scene` and `gfx::ImGuiRenderer`. It names rhi types through the aliases in `gfx/gpu.h` and has no Vulkan calls, enums or types.

gfx and the client are compiled once per graphics api the platform has (Vulkan everywhere, Metal on macOS, D3D12 on Windows), each copy in an inline namespace of its own (`gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE`), and linked into one client. `SPEEDO_GRAPHICS_API` picks the api at run time; the default is Vulkan on Windows and Linux and Metal on macOS. docs/notes/build.md describes the build side.

- `gfx::Scene` (`gfx/scene.h`) is what is drawn and how it is lit: model, image, environment, materials, lights, animation, default resources and the `Renderer`. Loads run in tasks and install on the draw thread; `Update` and `Record` run per frame on it. Its state is an `Impl` in `scene.cpp` whose lambdas capture `this`, so the application destroys it in `Shutdown`, after the tasks and draw calls that may use it.
- `gfx/graphicsqueue.h` has the draw thread's queue helpers (`UpdateBufferOnGraphics`, `TransitionThenBind`, `RetireAfterGraphicsWork`).

### client

`client::WindowedApplication` owns the rhi, views, scene, imgui layer and renderer, and keeps the frame loop (`client/windowedapplication.cpp`). `client::Client` adds the server connection and the task chains.

`ClientCreate` (`client/capi.cpp`) chooses the graphics api once, from `SPEEDO_GRAPHICS_API`, and `ClientMain` and `ClientDestroy` call that api's copy of the client; a name the platform lacks, or an unknown one, fails hard.

The server (`src/server`, an application of its own that links no graphics or platform code) and the client talk through a small RPC stub: the server binds a zeromq REP socket on `tcp://*:5555` and the client's REQ socket connects to `tcp://localhost:5555`. Requests are zpp::bits RPC calls (`server::RpcSay`) made by the `Rpc` task chain on each side, which polls once and requeues itself rather than blocking (core.md, "Parallel work is tasks; callables are templates or tasks, not `std::function`").

`Draw` runs the frame in phases: `InternalPrepare` (before the frame, as it submits and waits of its own: window changes, `Scene::Prepare`, the preview), then a `FrameContext` through `InternalUpdate` (per frame buffers, before the command buffer is begun, since updates submit buffers of their own), `InternalRecord` (preview, scene with the ui over it, captures in `client/framecapture.cpp`) and `InternalSubmit`. The passes depend on one another within a frame, so they do not go through the `drawCalls` queue.

Other files: `client/ui.cpp` (menus, windows, autoload variables), `client/loading.cpp` (files by type, zip archives extracted into the user profile, folders), `client/windowedapplicationdetail.h` (shared internals). Menus hold what is picked or switched; a setting with many options is a window a menu item opens (`SPEEDO_SHOW_SKY`, `SPEEDO_SHOW_GLOBAL_ILLUMINATION`, `SPEEDO_SHOW_RAY_TRACING` open them at startup), or for a view's camera a popup its camera icon opens. A checkbox for something that cannot run now is greyed out and unchecked, its setting kept (`SmallCheckbox` with `available`).

## The subsystems

### Fullscreen and presentation

- Fullscreen (Alt+Enter, View > Presentation) follows `WindowState::fullscreenMode` (`FULLSCREEN_MODE_*`, `SPEEDO_FULLSCREEN`): exclusive (default), borderless, or on macOS native.
- The same menu sets the present mode and image count (`Swapchain::Configure`, applied by `Draw`; `SPEEDO_PRESENT_MODE`, `SPEEDO_SWAPCHAIN_IMAGE_COUNT`), within the surface's limits and `SHADER_TYPES_OUTPUT_IMAGE_COUNT`.
- The main thread never waits for the draw thread. `OnResizeFramebuffer` only sets `myResizeRequested`; `Draw` recreates the swapchain.
- Window changes (fullscreen, size, monitor) go through `RequestWindowChange`: `Draw` waits for the gpu and for presents (`Swapchain::WaitPresented`), releases the swapchain, has the main thread make the change (`CallOnMain`), skips frames meanwhile, then makes a new swapchain. Under fifo, frames queued across a display mode change are never shown and the driver hangs on them in swapchain creation or destruction.
- Every other recreation (present mode, image count, out of date, user resize) is from the old swapchain (`oldSwapchain`), without waiting.
- Frames present from the queue `Swapchain::GetPresentQueueType` names: a dedicated compute queue whose family can present (images shared concurrently), else the graphics queue.
- `SPEEDO_PRESENTATION_TEST=<step>[;<step>...]` runs these switches, a step every `SPEEDO_PRESENTATION_STEP_FRAMES` frames, and traps if no frame draws for 10 s; `scripts/assettest.ps1 -Presentation` runs it alone in the foreground.
- On Windows exclusive fullscreen also makes the swapchain exclusive (`Swapchain::SetExclusiveFullscreen`), composited until the window is in the foreground.

### Headless

`SPEEDO_HEADLESS=1` (`assettest.ps1 -Headless`) runs without a display, for locked screens and runners without one.

- glfw's null platform is used (`PlatformIsHeadless`): an imaginary 1920x1080 window. `PlatformWaitEvents` waits on a condition variable that `PlatformWakeMain` notifies; `platform::imgui` supplies imgui's size, scale and time itself.
- The client gives rhi no window (`RHIInitializationData::window` 0: no surface or swapchain) and draws into a `gfx::ImageOutput` with the ui's passes (`drawsUi`), sized as `SPEEDO_WINDOW_SIZE`. Nothing is acquired or presented, and `SPEEDO_CAPTURE` reads the image back.

### The file browser

File > Open... (`client/browser.cpp`, `InternalDrawBrowser`) lists a folder's subfolders and loadable files (models, zip archives, images, panoramas) as tiles, with selection, keyboard stepping, "Include subfolders" and kind filters.

- Only visible rows are built (`ImGuiListClipper`) and only they ask for thumbnails; a slot drawn last frame is never evicted, which made visible tiles flicker. Listings run on the executor and a newer one drops an older one's result.
- The entry last clicked is previewed, one preview load at a time, and shown only once it is the focused entry's.
- Opening goes through `InternalOpen`: one model as is, several as one (`ModelArrangement`), the rest by type; its models stand on what the Environment window says (`WishedGround`: the ocean, the ground plane or nothing). File > Open Recent keeps the last `kRecentFileCount` in `<user profile>/recent.txt`.
- Test drivers: `SPEEDO_BROWSE`, `SPEEDO_BROWSE_SELECT`, `SPEEDO_BROWSE_ENVIRONMENT`, `SPEEDO_BROWSE_RECURSIVE`, `SPEEDO_BROWSE_KINDS`, `SPEEDO_BROWSE_OPEN`, `SPEEDO_BROWSE_OPEN_FRAME_COUNT`.

### Thumbnails and the preview

`client::Preview` (`client/preview.h`) is a second off-screen scene with its own pipeline, views and `ImageOutput`, lit by the sky, without clouds, fog, indirect lighting or model BVHs (`ModelBvh::kNone`). The ui shows it with `ImGuiLayer::AddTexture`; dragging orbits the model (`Views::Orbit`). It lives until `Shutdown`, since its loads install from draw calls and timeline callbacks.

`client::Thumbnails` (`client/thumbnails.h`) is an rgba8 atlas, one imgui user texture whose slots are reused least recently drawn first. Tiles are made on the executor from an image, a panorama, the model's bundled `screenshot/`, or else a capture of its preview (`Preview::RequestCapture`).

- Cached under `<user profile>/thumbnails`, written beside the entry and renamed over it, keyed by the source file's path, size and time (for captures also the files the render reads).
- A capture's header carries its version: the importers' versions and the client's look (`RenderVersion` in `thumbnails.cpp`, a hash of the shader sources plus a `renderer-vN` tag to bump when C++ changes how a model is drawn). An out of date capture is shown until drawn again. Unused entries are pruned after 30 days (`Thumbnails::Prune`).
- The image preview is a second, uncached `Thumbnails` (`RequestPreview`, `GetPreview`), made by `Draw` under the draw lock before the frame.

### ImGui's renderer

`gfx::ImGuiRenderer` (`gfx/imguirenderer.h`) draws imgui on rhi alone; rhi knows nothing of imgui. It has a pipeline of its own and the layout "ImGui" (`imgui.slang`).

- Vertices are pulled from a host visible buffer per frame slot (rhi's pipelines have no vertex input). Each draw's texture is a slot of one array (`gImGuiTextures`, `SHADER_TYPES_IMGUI_TEXTURE_COUNT`; slot 0 a white default). The first vertex is pushed as a constant and the draws' vertex offset is 0, because slang's `SV_VertexID` omits the base vertex.
- imgui's textures are created on the ui thread (`UpdateTextures`); the draw thread binds them, records uploads and releases them once no frame uses them (`PrepareFrame`). A texture id is a slot plus a generation (`TextureId`), so drawing a released or foreign texture fails by name.
- The menu bar, menus and popups are frosted panels: the client collects their rectangles each frame (`UiBlurRect`, `FrameInputs::uiBlurRects`), and the UI Blur X and UI Blur Y passes blur the output under them, a thread per pixel of each panel, before imgui draws its translucent panels over it. The passes run only while a panel is open.
- Assumptions about imgui fail at compile time (`imguirenderer.cpp`) when imgui or `imconfig.h` changes: vertex layout, color channel order, index size, texture id type and the push constants' layout.

### Shaders

Shaders are gfx's: the slang sources and the headers they share with the C++ (`gfx/shaders/`, by topic in `gfx/shaders/types/`), and `gfx::ShaderLoader`, which compiles them for `rhi::kShaderFormat` and reflects their bindings into a neutral `rhi::ShaderSet` (`rhi/shaderset.h`). rhi does not link slang. `Pipeline::CreateLayout` turns a `ShaderSet` into descriptor set layouts, and `RHIInitializationData::descriptorPoolSizes` carries the app's pool needs.

- The main layout's module `shaders.slang` is parts by area (`bindings`, `common`, `shading`, `shadows`, `gi`, `tonemap`, ...), each a file of the module (`implementing speedo`, pulled in by `__include`): a part sees what every other declares and what the modules `shaders.slang` imports make public. Macros don't cross the files, so a part includes the macro headers it uses: `bindings.h`, a name per parameter block field (`gTextures` for `gSetGlobalTextures.gTextures`, ...), and `rayquery.h`, the ray query switches' defaults (docs/slang-modules-plan.md).
- What more than one compile uses is a library's module, imported: asset's (`asset/shaders.slang`: the vertices, and `math.h`, the numbers every library's slang uses, named once: `kPi`, `kTwoPi`, ...), world's (`world/shaders.slang`: all of `world/shaders`, the shared headers and the functions the cpu runs too), gfx's shared types (`gfx/shaders/types.slang`) and gfx's functions that more than one layout or tool uses (`gfx/shaders/shared.slang`: `clip.h`, `color.h`, `harmonics.h`, `sampling.h`, `sky.h`, `ocean.h`), and the BVH traversal, which the main layout and the tools' BVH kernels import (`gfx/shaders/bvh.slang`, a module of its own: no other compile uses the shared functions). A module's declarations, and its structs' members, are `public` where another module uses them; one module a library, so a library's slang is loaded once a session.
- The headers C++ and slang share (gfx's `types/`, world's `world/shaders`, asset's `asset/shaders`) are included by C++ by their paths from `src` (`#include <world/shaders/air.h>`). In slang each library's are one module, which the shaders import (`import world.shaders;`: `src/world/shaders.slang`, `src/asset/shaders.slang`, and `gfx/shaders/types.slang`, which imports world's), so that a type is declared once however many files use it. `src` is an include and search path of C++'s and of every slang compile (`ShaderLoader::IncludePaths`: the shader directory and the root two above it; CMake's slangc commands, `-I` from the build directory). A layout's parts (`.slang`) stay included beside it.
- Through the modules the headers give slang only what is public: their constants are typed constants (`SHADER_CONSTANT` in `asset/shaders/shared.h`: `public static const let` in slang, `inline constexpr` in C++, so none is used in an `#if` and none before it is defined), their structs (`SHADER_PUBLIC`), fields (the field macros, `SHADER_PUBLIC` on a member of a struct type) and enums public. Macros don't cross an import: a file that uses `shared.h`'s (`FLT_MAX`, the field macros) includes it.
- The `types/` headers' constants are named `SHADER_TYPES_*`, the slots' enums' too (unscoped, so their names are global in every file that imports or includes them): what the headers give both languages is told apart from the names of the files that include them, `windows.h`'s macros among them. Not their language shims (`FLOAT4`, `UINT1`, `alignas`, ...), nor `HARDWARE_RAY_QUERY` and `HARDWARE_RAY_QUERY_WATCH`, the switches the shader compiler sets (their defaults in `shaders.slang`).
- Entry points are chosen by name and stage, not by `[shader(...)]` attributes.

### The shaders compile in the background

A first launch's compile runs behind a progress bar while the ui runs.

- `Scene`'s constructor starts a task compiling its four layouts (z prepass, main, flares, environment filter) into the shader cache with one `ShaderLoader`. `Scene::Prepare`, called by `Draw` before each frame, finishes the rest once it is done.
- Until then the scene is not ready: `Record` draws a frame graph of its own (cleared output, then the ui), `Update` and `Resize` do nothing, loads import but their installs wait (`WaitUntilReady`), and the preview is not made. The Loading window shows "Compiling shaders".
- Slang is not thread safe, even across global sessions, so a `ShaderLoader` is the only one alive (`ENSUREF` in its constructor) and its users take turns.
- A layout compiles in worker processes (`shadercompileworker`, `SPEEDO_SHADER_WORKER_COUNT`, 0 compiles in process): round one keys each entry point by the hash of its HLSL source, round two compiles the entry points the cache lacks, in parallel (docs/shader-compile-plan.md).
- The cache is the profile's `shader-cache` (`ShaderLoader::CachePathIn`), or the folder `SPEEDO_SHADER_CACHE` names, which profiles share (the test scripts' do: the checkout's default profile's), with round one's results kept as `keys-<hash>.bin` (`KeysRecord` in `shaderloader.cpp`). Nothing of the client's is written beside the executable: a build's folder holds what was compiled into it alone. Nothing in the client removes cache files; `scripts/prune-shader-cache.ps1` does.
- Because clients compile shaders at startup and reload them when their sources change, editing a `.slang` file or a shader header, or rebuilding, while clients run breaks them or leaves a batch of runs on mixed shaders.
- Shaders reload when their sources change (`Scene::WatchShaders`, `SPEEDO_SHADER_RELOAD`): compiled on the executor, then between frames the modules are replaced and pipelines remade (`Pipeline::ReplaceShaders`), bindings kept. A failed compile keeps the old shaders; changed resources need a restart. The preview's scene follows the window's reloads (`Scene::FollowShaders`).
- Shader work iterates faster on Vulkan (`SPEEDO_GRAPHICS_API=vulkan`) and is checked on D3D12 before a commit.

### The shader compiler library and precompiled shaders

The client links no slang, so an install compiles nothing and need not ship it.

- Everything that calls slang is the `shadercompiler` shared library (`gfx/shadercompiler.h`/`.cpp`), which `ShaderLoader` loads at its first compile (`core::DynamicLibrary`; `SPEEDO_SHADERCOMPILER_FILE`) and calls through two C entry points, serializing with zpp::bits. It uses core's headers but none of its compiled code, which would duplicate core's globals. `SPEEDO_SHADER_LOG=1` prints a compile's details.
- Every compile checks that each buffer's data has the same layout packed as under std430, since slang lays out Metal's buffers packed, and fails naming the fields (`CheckPackedLayout`; `asset/shaders/shared.h` says how to pad).
- `ShaderLoader::Load` reads an install's precompiled shaders where the source would be (`<stem>-<parameters hash>.shaderset`, `PrecompiledPath`), else the profile's cache (keyed by the compiler's binaries' sizes and times too, as round one's record: a rebuilt library may reflect differently), else compiles through the library, failing hard where nothing loads.
- `tools/shaderprecompile` writes them for every layout the client may load (`gfx/shaderlayouts.h`, with and without ray queries); `scripts/package.ps1` runs it into `precompiled-shaders`, which the Client component installs in place of the sources. Debug information follows the build (`kShaderDebugInfoLevel`).

### Pipelines made without waiting

Cold pipeline creation can take seconds each in a driver, so the frame never waits for it.

- Compute pipelines are made ahead: `Scene::Prepare` requests the environment layout's and the renderer's (`Renderer::ComputePipelineVariants`) through `Pipeline::RequestComputePipelines`, a task each ("Creating pipelines n of m"). They run in chains (`core::AddDependency`), as many as half the executor's threads, since all at once cold compiles starve the draw thread's task chain. A pipeline asked for ahead (a compute one, or a graphics one below) is created by whoever comes first: its task, or a binding that needs it now, which takes it from the task (`PipelineMapSync::requested`) rather than wait for one that hasn't begun. So a thread recording a frame waits only for a creation under way on another thread, never for a task that needs a thread (every one of the executor's may be recording: rendering.md, "Recorded in runs, on tasks").
- Graphics pipelines depend on render target formats set as a pass records, so a pass requests its own (`RequestDrawListPipelines`, `gfx/drawlist.h`; `Pipeline::RequestGraphicsPipeline`, from a copy of the state and bound layout) and records its draws only once none is missing. It asks for the variants its draws bind and no others: the generic variants of specialized draws are not made beside them, and the pipeline a pass binds ahead of its views is its first draw's (`FirstDrawVariant`). A variant being made counts as missing for its pass only where no other can draw in its place (rendering.md, "Shader tiers"); the progress (`Renderer::GetGraphicsPipelineProgress`: the exit's and the captures' counts, the ui's) has it missing either way, so that they wait for what the scene draws with in the end. Without an executor they are made on first use. Where a device can't compile two large ones side by side they are created one at a time (`DeviceLimits::graphicsPipelinesSerial`: KosmicKrisp, whose creations share one Metal compiler service with a memory ceiling the forward fragment kernels half fill each), the other tasks waiting on a lock.
- Every capture is of a frame that drew everything: no pipeline missing (`Renderer::GetGraphicsPipelineProgress`) and no install waiting (`Scene::HasPendingInstalls`). `SPEEDO_AUTOLOAD_EXIT` restarts its frame count while the scene isn't settled so, and the draw thread checks each frame after recording it, since a just installed model's draws ask for their pipelines only as they first record, after the ui has read the scene as settled. A frame that didn't draw everything saves no capture (the exit's waits for the next that does), starts a repeatable capture's count (`SPEEDO_REPEATABLE`) and a camera path (`SPEEDO_CAMERA_PATH`, `SPEEDO_CAPTURE_PATH`'s poses) over from the next frame, the sequences restarted there, and counts a view's capture's frames again.
- The window's scene keeps the graphics pipelines its passes asked for in the profile's `graphics-pipelines.<api>.txt` (`Scene::KeepGraphicsPipelines`) and requests them ahead at the next start (`Renderer::RequestGraphicsPipelinesAhead`). A file per graphics api: a variant's specialization is its api's (D3D12 has DXIL for its configuration's values alone, so another api's variants are ones it can't make).
- The profile's pipeline files are bounded separately (rhi.md, "Pipeline caches: kept in check").
- NVIDIA's driver cache can fill and then accept nothing, so the client points it (`RHIInitializationData::driverCachePath`) at the profile's `driver-cache`, empties it at startup when over 90% full, unless `__GL_SHADER_DISK_CACHE_PATH` is set. The driver reads these variables as it loads, so platform must not call `glfwVulkanSupported()` at startup.

### Tools

`src/tools` has the programs beside the client, each its own CMake target in `CMakeLists.txt` linking core or gfx.

- `assettest` (`assettest.cpp`): imports the models and images it is given (files, directories, zip archives) the way the client does and checks the results, one PASS, WARN or FAIL line each, exit 1 if any fails. It also checks the environment kernels, the BVH traversal against brute force and the lens prescriptions on the cpu, through the two kernel sets below. Driven by `scripts/assettest.ps1` (the quick tier, the full sets, CI); docs/notes/assets.md, "assettest".
- `environmentkernels*` (`.h`, `.cpp`, `environmentkernelsbridge.*`): `gfx/shaders/environment.slang`'s kernels (sky, downsample, specular, sheen and irradiance prefilters, the sky's tables) compiled by `slangc -target cpp` into `environmentkernels.generated.cpp`, a build step of `assettest`, and run on the cpu in the order the client's `gfx::EnvironmentFilter` runs them on the gpu, so the tests check what the client draws with. The bridge keeps slang's prelude, which declares many names globally, away from the gfx and glm headers.
- `bvhkernels.slang`, `bvhkernelsbridge.*`: `gfx/shaders/bvh.slang`'s traversal (entry points `BvhTrace` and `BvhTrace2`) compiled to c++ the same way, one thread per ray, so that `assettest` checks the indirect lighting's BVH against brute force.
- `imagecompare` (`imagecompare.cpp`, `capture.h`): measures a capture against a reference and fails by thresholds; what `scripts/visualtest.ps1` and `scripts/researchcompare.ps1` judge by. `--self-test` checks the measures. docs/visual-testing-plan.md, "imagecompare".
- `imagesheet` (`imagesheet.cpp`, `capture.h`): an image's size, a png or jpg as a bmp, and compositions of images (bmp, png or jpg, each fit to a rectangle) and wrapped labels (a TrueType font through stb_truetype, antialiased; the scripts pass the client's Roboto) into a png, jpg or bmp; what `scripts/researchcompare.ps1` makes its sheets with and `scripts/researchchart.ps1` the chart of every platform's captures, the same on every platform.
- `convergence` (`convergence.cpp`, sharing `capture.h`): how long a still view takes to settle, from the captures of one pose repeated: the difference from the settled image per capture, the noise, and the frames until it stays under limits. Run by `scripts/perfbaseline.ps1 -Convergence`; docs/performance-plan.md.
- `rhitest` (`rhitest.cpp`, kernels `rhitest*.slang`): rhi's work on each backend the build has, or those named (`rhitest [shader dir [backend...]]`, from the checkout's root), compared against Vulkan's; exit 0 when every backend passes. `compile` names none: the shader compile checks alone, which need no gpu. A developer's check for backend work; CI's Metal step runs `compile` (the runner's gpu has no Metal 4); docs/notes/rhi.md, "`rhitest`: rhi checked against Vulkan", and docs/backends-plan.md.
- `neuralbench` (`neuralbench.cpp`, `neuralbench.slang`): what a neural radiance cache costs in plain compute on each backend, against cells of running means; a developer's benchmark, on a gpu doing nothing else. docs/notes/indirect-lighting.md, "A neural radiance cache".
- `shadercompileworker` (`shadercompileworker.cpp`): one shader compile in a process of its own, `shadercompileworker <request file> <response file>`, through the shader compiler library beside it, since slang is not thread safe. Started by `gfx::ShaderLoader`, several at once, not by hand; docs/shader-compile-plan.md.
- `shaderprecompile` (`shaderprecompile.cpp`): writes the precompiled shader sets an install loads, `shaderprecompile <shader dir> <out dir> [format...]`. Run by `scripts/package.ps1`; see "The shader compiler library and precompiled shaders".
- `taskbench` (`taskbench.cpp`): the task system's overheads and the task pool's peak use (submit, call, chain, foreach, nested, alloc). A developer's benchmark; core's tasks are in docs/notes/core.md.
- `filebench` (`filebench.cpp`): ways of reading a file whole (std streams, stdio, mapped files) and, with `--import` or `--zip`, the importers' and `core::zip`'s times. A developer's benchmark; it uses streams and stdio on purpose, being what it measures.
- `macos/`: `mslcheck.mm` compiles MSL files with Metal's runtime compiler (built and run by `shadercheck.ps1 -Validate`); `rtrepro.mm` reproduces Metal 4 ray queries under contention between processes and `contend.ps1` runs several processes at once on the gpu, stopping them at the first gpu restart (docs/notes/indirect-lighting.md, "Hardware ray queries"); `svgrender.swift` renders an SVG to a PNG (`scripts/package/make-icons.ps1`).
- `compat/stdfloat`: a `<stdfloat>` shim on `assettest`'s include path, for slang's c++ prelude, which includes it where libc++ has none.

### Tests

`src/tests` is a Catch2 stub: `main.cpp` runs a `Catch::Session` and `utils.cpp` holds one factorial test case. No target in `CMakeLists.txt` builds it, so it runs nowhere. The testing that counts is the scripts: `scripts/assettest.ps1` (importers, kernels, validated client runs) and `scripts/visualtest.ps1` (image checks), described in docs/visual-testing-plan.md.

### shadercheck.ps1

`scripts/shadercheck.ps1 -Preset <preset> -Target metal|hlsl|dxil [-Work <dir>] [-Validate]` compiles every shader layout the client loads (the scene's with and without ray queries, ImGui's, `EnvironmentFilter`'s) with the install's `slangc` to another backend's target, each entry point alone with the client's options. `-Validate` checks the output: Metal's runtime compiler through `mslcheck` on macOS, DXC for `dxil` on Windows. Run it after a shader change to see that it still compiles for the backends the client is not running on (docs/backends-plan.md).