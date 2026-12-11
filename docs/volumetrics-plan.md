# Volumetrics plan: light scattered in the air

Light scattered in the air from every light source, shadowed as surfaces are, with fog set in the environment's settings. Later, fog banks and clouds (docs/backlog.md).

The air already has a volume: Aerial Perspective (Hillaire 2020; docs/notes/sky.md, `aerialperspective.slang`), 160x90 cells across a view and 64 slices from the eye to 200 km. It is marched per cell each frame with a history over its first 40 slices. Its medium is the sky's air and an exponential fog layer (visibility and height). It is lit by the sun (or the moon), shadowed by the sun's cascades (`AerialPerspectiveShadow`), and by the probes' light for the multiple scattering (`AerialPerspectiveAmbient`). The composite and the traced rays apply it. What it lacks:

- **The other lights**: points, spots, the model's directional lights and emissive triangles don't scatter in the air. They are only dimmed by the fog on their way to a surface (`LightFog`).
- **Fog without the physical sky**: the volume runs only where the physical sky is the environment (`scene.cpp`: aerial perspective needs the sky installed and not replaced), so a panorama, a uniform environment or a model's own outdoor light has no fog at all.
- **Slices for a room**: the slices grow by a constant factor from 1 m to 200 km, about a dozen within 10 m. A light's cone across a room would be a few slices deep.
- **Fog's own settings**: only its visibility and height. Its phase is fixed (`SHADER_TYPES_FOG_G`), its albedo white.
- **Settings in one place**: the fog and the air are in the Physical Sky window, under the sun's and the sky's own settings. The environment's light (intensity, rotation, backdrop, merged lights) is split between that window and the Environment menu.

Status: steps 1 to 6 done (the banks' first iteration: one floor per scene, their structure within the near volume alone); step 7: the cloud layer in the sky (7a), its shadows (7b) and the clouds in the environment's light (7c) done; rain curtains and lightning later. Independent of the reservoir work on branches (docs/regir-plan.md): the emitters' scattering samples the light tree (`EmitterPick`), or ReGIR's grid if that lands.

The look the user is after: the reference pictures in `temp/inspiration/volumetrics/` (screenshots of a game's trailer, kept out of the repository): ground fog in banks between a city's towers under broken clouds, lit by a low sun; a rain curtain under a storm cell at sunset; sun shafts through trees into a meadow's mist; and a night storm, lightning lighting the clouds from within, every lamp along a pier haloed in the wet air.

## How it is judged

- **Pictures**: FogHall.gltf (shafts in dense fog), a scene with spot and point lights in fog, MovingInterior with fog (lights through moving things), Sponza by day; the user's eye on each, A/B against the step before.
- **Time**: the Aerial Perspective pass and any new pass, interleaved runs at 2560x1440 balanced.
- **Noise**: the frames' blotches in the air, as the ReSTIR GI work measured them on surfaces.

## The steps

1. **The Environment window**: one window (View > Environment...) for what lights the scene from outside and what fills the air, in sections:
   - the environment's light: the physical sky, a panorama or a uniform colour, its intensity, rotation, backdrop, the merged lights;
   - the sun and the sky: time, place, the sky with the model's lights;
   - the air: visibility, aerial perspective, light shafts;
   - the fog: on, visibility, height, colour (albedo), anisotropy.
   
   The Physical Sky window's controls move there, with the same variables (`SPEEDO_*`, pose settings, Copy Scene) and new ones for the fog's colour and anisotropy.
2. **Fog with any environment**: the volume runs where fog is on, whatever the environment. Without the physical sky it marches the fog alone (no sky air), lit by the environment's light where the probes hold none.
3. **Slices for the scene**: done as a second, near volume (`fogvolume.slang`, docs/notes/sky.md): the aerial perspective's march, a cell's ray at a time with the lights at each slice's middle, gave Bistro's night fog no halo about its lamps (their light no nearer than a slice's length, 2 m at 10 m) and the emitters' picks in coloured dots. The near volume's cells are lit each on its own at a point turned every frame, kept over frames, and summed along their rays; past its reach the aerial perspective's volume holds the fog.
4. **The punctual lights scatter**: points, spots and the model's directional lights in the march, each by the fog's phase, its falloff and its shadow map read at the cell's point (`PlaceInShadowMap` without a normal, as `AerialPerspectiveShadow` does the sun's cascades), lights past their range skipped. A light without a shadow view scatters unshadowed, as its surfaces' light would be.
5. **The emitters scatter**: a few emitter points a cell a frame from the light tree (`EmitterCandidates`, or ReGIR's grid if it lands: docs/regir-plan.md), shadowed by rays through the BVHs (`ShadowOccluder`, both ray query variants), accumulated by the history.
6. **Fog banks**: a second layer of fog, low and dense, that lies in banks and wisps rather than evenly, drifting with the wind, as the city's and the meadow's do. The haze stays as it is.
   - Its density: a dense ground layer (its visibility within a bank and its scale height) times a coverage mask, the share of the ground the banks cover cut from 3D noise (fBm, domain warped for wisps) at the banks' size, the noise's frame moving with the wind (its offset kept on the cpu by the frame's time, so repeatable runs repeat). Noise in the shader, no texture: a few octaves per lookup cost little against a cell's lights.
   - The near volume takes it per cell (the jittered point's in Fog Scattering, the middle's in Fog Integrate), and the sun's light through it a few steps toward the sun (the banks shade themselves: lit tops, dim insides).
   - Past the near volume, the aerial perspective's march, the backdrop (`FogToSky`) and the lights' light through it (`LightFog`) take the layer at its mean density (coverage times its density): structure only where the cells resolve it, at first.
   - Settings in the Environment window's Fog section (Fog Banks: on, visibility, height, coverage, size, wind speed and direction), with variables and Copy Scene. Off by default.
   - Judged on Sponza's and Bistro's courtyards by day and night, FogHall, against the reference pictures; the near volume's flicker and time as step 3's.
   - Later: local volumes of fog placed in the scene (a box or a sphere with its own density and falloff); the banks over terrain and many models, on the ground under each point rather than one floor (the user's note: as the client grows into an engine); their structure past the near volume.
   - Done as planned, with the banks on the scene's floor (`ModelDesc::floor`, found at import: Bistro's lowest point is 4.7 m under its street) and the sun's light scattered more than once in a thick fog (Wrenninge's octaves), docs/notes/sky.md.
7. **Clouds**: a cloud layer marched per pixel at low resolution with its own history (as Schneider's Nubis and Hillaire's Frostbite clouds), lit by the sun with a multiple scattering approximation and the sky's light, casting shadows on the scene (a shadow map of the layer) and on the fog; a storm's rain curtain as a dense column under a cloud; lightning as a short-lived light inside a cloud, lighting it and the fog from within. In parts:
   - 7a, the layer in the sky: done (docs/notes/sky.md, "Clouds"), a ray a block of 4x4 pixels a frame kept at every pixel over frames, the light diffused through a thick cloud besides Wrenninge's octaves.
   - 7b, their shadows: done (docs/notes/sky.md, "Clouds"): a map over the ground of what the layer lets through of the sun's light, read by the lights' falloff (surfaces, traced hits, the indirect lighting, relit as the shadow drifts) and by the fog's and the air's sun (their shafts).
   - 7c, in the environment: done (docs/notes/sky.md, "Clouds"): a map of the clouds over the sky from the eye, a share of it marched a frame, which the environment's lookups lay over its radiance (reflections, the indirect lighting's rays, the fog), and what they change of its irradiance.
   - 7d, their lighting fitted to a path traced reference (the Clouds (reference) debug view): done (docs/notes/sky.md, "Clouds"): the light diffused through the cloud about each point by the cloud toward the sun, away from it, above and below, the last three from a volume of the clouds' density and depths about the eye.
   - Later: rain curtains and lightning.
8. **Later**: Volumetric ReSTIR (Lin et al. 2021) if the scattering of many lights stays noisy.
