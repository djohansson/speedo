# Volumetrics plan: light scattered in the air

Light scattered in the air from every light source, shadowed as surfaces are, with fog set in the environment's settings. Later, fog banks and clouds (docs/backlog.md).

The air already has a volume: Aerial Perspective (Hillaire 2020; docs/notes/sky.md, `aerialperspective.slang`), 160x90 cells across a view and 64 slices from the eye to 200 km. It is marched per cell each frame with a history over its first 40 slices. Its medium is the sky's air and an exponential fog layer (visibility and height). It is lit by the sun (or the moon), shadowed by the sun's cascades (`AerialPerspectiveShadow`), and by the probes' light for the multiple scattering (`AerialPerspectiveAmbient`). The composite and the traced rays apply it. What it lacks:

- **The other lights**: points, spots, the model's directional lights and emissive triangles don't scatter in the air. They are only dimmed by the fog on their way to a surface (`LightFog`).
- **Fog without the physical sky**: the volume runs only where the physical sky is the environment (`scene.cpp`: aerial perspective needs the sky installed and not replaced), so a panorama, a uniform environment or a model's own outdoor light has no fog at all.
- **Slices for a room**: the slices grow by a constant factor from 1 m to 200 km, about a dozen within 10 m. A light's cone across a room would be a few slices deep.
- **Fog's own settings**: only its visibility and height. Its phase is fixed (`SHADER_TYPES_FOG_G`), its albedo white.
- **Settings in one place**: the fog and the air are in the Physical Sky window, under the sun's and the sky's own settings. The environment's light (intensity, rotation, backdrop, merged lights) is split between that window and the Environment menu.

Status: steps 1 to 5 done; step 6 next. Independent of the reservoir work on branches (docs/regir-plan.md): the emitters' scattering samples the light tree (`EmitterPick`), or ReGIR's grid if that lands.

The look the user is after: the reference pictures in `temp/inspiration/volumetrics/` (screenshots of a game's trailer, kept out of the repository): ground fog in banks between a city's towers under broken clouds, lit by a low sun; a rain curtain under a storm cell at sunset; sun shafts through trees into a meadow's mist; and a night storm, lightning lighting the clouds from within, every lamp along a pier haloed in the wet air.

## How it is judged

- **Pictures**: FogHall.gltf (shafts in dense fog), a scene with spot and point lights in fog, MovingInterior with fog (lights through moving things), Sponza by day; the user's eye on each, A/B against the step before.
- **Time**: the Aerial Perspective pass and any new pass, interleaved runs at 2560x1440 balanced.
- **Noise**: the frames' blotches in the air, as the ReSTIR GI work measured them on surfaces.

## The steps

1. **The Environment window**: one window (View > Environment > Environment...) for what lights the scene from outside and what fills the air, in sections:
   - the environment's light: the physical sky, a panorama or a uniform colour, its intensity, rotation, backdrop, the merged lights;
   - the sun and the sky: time, place, the sky with the model's lights;
   - the air: visibility, aerial perspective, light shafts;
   - the fog: on, visibility, height, colour (albedo), anisotropy.
   
   The Physical Sky window's controls move there, with the same variables (`SPEEDO_*`, pose settings, Copy Scene) and new ones for the fog's colour and anisotropy.
2. **Fog with any environment**: the volume runs where fog is on, whatever the environment. Without the physical sky it marches the fog alone (no sky air), lit by the environment's light where the probes hold none.
3. **Slices for the scene**: done as a second, near volume (`fogvolume.slang`, docs/notes/sky.md): the aerial perspective's march, a cell's ray at a time with the lights at each slice's middle, gave Bistro's night fog no halo about its lamps (their light no nearer than a slice's length, 2 m at 10 m) and the emitters' picks in coloured dots. The near volume's cells are lit each on its own at a point turned every frame, kept over frames, and summed along their rays; past its reach the aerial perspective's volume holds the fog.
4. **The punctual lights scatter**: points, spots and the model's directional lights in the march, each by the fog's phase, its falloff and its shadow map read at the cell's point (`PlaceInShadowMap` without a normal, as `AerialPerspectiveShadow` does the sun's cascades), lights past their range skipped. A light without a shadow view scatters unshadowed, as its surfaces' light would be.
5. **The emitters scatter**: a few emitter points a cell a frame from the light tree (`EmitterCandidates`, or ReGIR's grid if it lands: docs/regir-plan.md), shadowed by rays through the BVHs (`ShadowOccluder`, both ray query variants), accumulated by the history.
6. **Fog banks**: a density that varies in the near volume's cells (the medium is per cell already): noise over the ground layer, drifting with the wind, so the fog lies in banks and wisps as the city's and the meadow's do, and local volumes of fog placed in the scene; past the near volume, the aerial perspective's march takes the same density coarsely.
7. **Clouds**: a cloud layer marched per pixel at low resolution with its own history (as Schneider's Nubis and Hillaire's Frostbite clouds), lit by the sun with a multiple scattering approximation and the sky's light, casting shadows on the scene (a shadow map of the layer) and on the fog; a storm's rain curtain as a dense column under a cloud; lightning as a short-lived light inside a cloud, lighting it and the fog from within.
8. **Later**: Volumetric ReSTIR (Lin et al. 2021) if the scattering of many lights stays noisy.
