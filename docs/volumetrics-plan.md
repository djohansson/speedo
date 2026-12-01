# Volumetrics plan: light scattered in the air

Light scattered in the air from every light source, shadowed as surfaces are, with fog set in the environment's settings. Later, fog banks and clouds (docs/backlog.md).

The air already has a volume: Aerial Perspective (Hillaire 2020; docs/notes/sky.md, `aerialperspective.slang`), 160x90 cells across a view and 64 slices from the eye to 200 km. It is marched per cell each frame with a history over its first 40 slices. Its medium is the sky's air and an exponential fog layer (visibility and height). It is lit by the sun (or the moon), shadowed by the sun's cascades (`AerialPerspectiveShadow`), and by the probes' light for the multiple scattering (`AerialPerspectiveAmbient`). The composite and the traced rays apply it. What it lacks:

- **The other lights**: points, spots, the model's directional lights and emissive triangles don't scatter in the air. They are only dimmed by the fog on their way to a surface (`LightFog`).
- **Fog without the physical sky**: the volume runs only where the physical sky is the environment (`scene.cpp`: aerial perspective needs the sky installed and not replaced), so a panorama, a uniform environment or a model's own outdoor light has no fog at all.
- **Slices for a room**: the slices grow by a constant factor from 1 m to 200 km, about a dozen within 10 m. A light's cone across a room would be a few slices deep.
- **Fog's own settings**: only its visibility and height. Its phase is fixed (`SHADER_TYPES_FOG_G`), its albedo white.
- **Settings in one place**: the fog and the air are in the Physical Sky window, under the sun's and the sky's own settings. The environment's light (intensity, rotation, backdrop, merged lights) is split between that window and the Environment menu.

Status: steps 1, 2, 4 and 5 done, step 3 next (the user's review of the pictures first). Independent of the reservoir work on branches (docs/regir-plan.md): the emitters' scattering samples the light tree at the cells' points (`EmitterCandidates`, as the voxels' samples do), or ReGIR's grid if that lands.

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
3. **Slices for the scene**: the near slices spread over the scene's reach (from the model's bounds, `sceneDepths`), finer where the lights are, either by spending the existing volume's slices differently or with a second, near volume. Decided by the pictures of step 4 and the time.
4. **The punctual lights scatter**: points, spots and the model's directional lights in the march, each by the fog's phase, its falloff and its shadow map read at the cell's point (`PlaceInShadowMap` without a normal, as `AerialPerspectiveShadow` does the sun's cascades), lights past their range skipped. A light without a shadow view scatters unshadowed, as its surfaces' light would be.
5. **The emitters scatter**: a few emitter points a cell a frame from the light tree (`EmitterCandidates`, or ReGIR's grid if it lands: docs/regir-plan.md), shadowed by rays through the BVHs (`ShadowOccluder`, both ray query variants), accumulated by the history.
6. **Later**: fog banks (local volumes of density), clouds, and Volumetric ReSTIR (Lin et al. 2021) if the scattering of many lights stays noisy.
