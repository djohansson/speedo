# Slang modules

The shaders as slang's module system lays them out ([Modules and Access Control](https://docs.shader-slang.org/en/latest/external/slang/docs/user-guide/04-modules-and-access-control.html)), the way its authors intend: a module's primary file declares it (`module m;`), its other files say they implement it (`implementing m;`) and are pulled in by `__include`, and other modules `import` it. What it changes:

- A file without a `module` declaration, `__include` or an access modifier is compiled in the legacy language, every declaration public, a mode the guide says may be deprecated. With any of them, declarations are `internal` unless marked `public`, and importers see only the public ones.
- Macros don't cross `import` or `__include`, either way: each file is preprocessed with its own state. The shared constants (`SHADER_TYPES_*`, `#define`s) don't reach an importer.
- A module is loaded once however many import it; a struct is the module's that declares it, so a header included into two modules declares two types.
- `#include` stays supported; the headers C++ shares are included where their module is.

Not for the generated code, which modules linked from source should leave as it is (each step compares it). Nor, as far as is known, for compile time (docs/shader-compile-plan.md: the front end is a small share; the cache keys entry points by their generated source); step 5 measures what slang's precompiled modules give.

## The steps

Each its own commit, the pictures the same before and after, shown where it can be by the generated code (the kernels' C++, the layouts' HLSL, `#line` aside), every layout compiled with and without ray queries (`shaderprecompile`), and from step 3 on compile times measured cold and warm.

1. **No file in the legacy language** (done). A `module` declaration on every file compiled for its entry points (the ImGui and Flare layouts, world's kernels, the tools'), as `shaders.slang` and `environment.slang` have.
2. **The compile's switches in a module** (done). The definitions a compile is given (`HARDWARE_RAY_QUERY`, `SHADER_TARGET_*`, `SHADERTYPES_H_GPU_TARGET`) reach the files a module `__include`s and the modules it imports, and a later compile in the same session with other definitions takes the imported module anew, by its own (one session serves every compile of a shader compiler's process).
3. **The shared headers importable** (done). Their constants typed constants through one macro (`public static const` in slang, `inline constexpr` in C++; none is used in an `#if`), their structs and enums public in slang through another (nothing in C++). Each library's shared headers one module's (asset's, world's, gfx's `types`), which the others import.
4. **The parts as module files.**
   - (a, done) The slang only headers in their library's module, their declarations and structs' members public: world's (`atmosphere.h`, `fog.h`, `clouds.h`, `noise.h`, `transmittance.h`, `waves.h`) in `world/shaders.slang` with its shared headers, gfx's that more than one layout or tool uses (`sky.h`, `ocean.h`, `clip.h`, `color.h`, `sampling.h`, `harmonics.h`) in `gfx/shaders/shared.slang`. One module a library, as step 3's, rather than one a header: no file renamed (`gfx/shaders/ocean.slang` is a part), and a library's slang loaded once.
   - (b, done) `bvh.slang`, which the tools' BVH kernels include too, a module of its own. `shaders.slang`'s parts `implementing speedo`, pulled in by `__include` (`giworld.slang` too, which `gi.slang` included), seeing what the module imports and including the macros they use: the bindings' aliases (`gTextures` and the rest, `bindings.h`) and the ray query switches (`rayquery.h`, apart, since the aliases would rename the fields `bindings.slang` declares).
5. **Precompiled modules** (measured, not kept). Slang's serialized modules (`.slang-module`) for what doesn't change between layouts would save only the libraries' front end, which a process's session does once: a small share of a second, against minutes of code generation cold and a second warm (the cache's); the main layout's module, the front end's larger part, is what an edit changes.

Then the ocean plan's step 4 goes on (docs/ocean-plan.md).
