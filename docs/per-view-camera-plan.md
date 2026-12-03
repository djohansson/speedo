# Per-view cameras

Each split screen view gets its own physical camera: what it looks through (one of the model's cameras, or its own free camera), its sensor, lens, focal length, focus, exposure, glare, motion blur and grain. The user's call: a small translucent camera icon in each view's top left corner opens a compact popup anchored under it with the camera's settings, closing on a click elsewhere; View > Cameras... and its window go.

## Where it starts

Every camera setting is global: `Scene::Settings` (exposure mode, aperture, shutter, ISO, compensation, lens, glare, focus mode and distance, continuous focus, motion blur, grain) and `Views` (sensor height, focal length, the lens's pinned focal length, margin and squeeze, the scene camera in use). Only the auto exposure (`ChosenExposure(view)`, `ViewData::exposure`) and the measures behind it and the autofocus are per view already; the focus reads view 0's. One `LensData` and one ghost list go to the gpu each frame (`gLensData[frame][0]`), which the Lens, depth of field, motion blur, bloom, flare, starburst and Sharpen passes read; each already finds a pixel's view by its viewport (`UpscaleViewAtUv`, `DofViewAt`, the sources' viewports), but motion blur's velocity pass, which reads no view.

## Design

- **Settings.** The camera's settings move into `gfx::ViewCamera` (the same atomics), one per view: `Scene::Settings::cameras[SHADER_TYPES_SPLIT_VIEW_COUNT]`. `Views` keeps a sensor height, a lens pin (focal length, margin, squeeze) and a scene camera per view. A view the grid adds copies the first view's camera.
- **Gpu.** `LensData` and the ghosts become per view (`gLensData[frame][view]`, `gLensGhosts[view * SHADER_TYPES_LENS_GHOST_COUNT + n]`), read by the pixel's view. A pass runs where any view needs it; a view whose camera has the effect off passes through (the pinhole's Lens pass copies, depth of field and motion blur zero, grain none, glare's share zero). The flare sources keep one list of 16 for all views (the brightest of them all), taken only from views with glare. The bloom chain stays one for the frame (it bled across viewports already); each view's share is applied in Sharpen.
- **Layout.** Each view's field of view is rendered wider by its own lens's margin, and its cell letterboxed by its own squeeze.
- **Exposure and focus.** `ChosenExposure(view)` takes the view's settings and its lens's aperture range; the focus is measured, held and acquired per view.
- **Interface.** A camera icon per view (drawn, translucent, brighter under the pointer) opens a popup with the Cameras window's contents for that view: Camera (Free, or one of the model's cameras), a Frame Model button (frames the model in that view, which becomes Free), the lens and the exposure sections. Hidden with the interface.
- **Variables.** The camera's variables (`SPEEDO_LENS`, `SPEEDO_APERTURE`, ...) set every view, as now. `SPEEDO_VIEW<n>_<NAME>` sets view n's alone (n as in `SPEEDO_CAMERA_VIEWS`, 1 to 3: the views after the first): `SPEEDO_VIEW1_LENS=tele-135`. Copy Scene writes the first view's as the plain variables and, for each other view, those that differ. A model's conditions set every view's, and put them back.

## Stages

Each a commit, its images compared before and after (repeatable captures, 1x1 and 1x2, the pinhole and a prime): the first two change nothing visible.

1. Done: gpu per view: `LensData` and the ghosts per view, the shaders reading the pixel's view's, the passes gated by any view; the cpu fills every view's from the global settings.
2. Done: settings per view: `ViewCamera`, `Views`' per view lens pin, sensor and layout, exposure and focus per view; the interface still sets every view.
3. Done: the scene camera per view (`UseSceneCamera(view, camera)`, the mirrored flag per view).
4. Done: the interface: the icons and popups, Frame Model as a button, View > Cameras... and `SPEEDO_SHOW_CAMERAS` removed.
5. Done: the variables per view, Copy and Paste Scene, the conditions for every view; docs/environment-variables.md, docs/notes/rendering.md.

How it works now is in docs/notes/rendering.md (the views, the physical camera, the lens).
