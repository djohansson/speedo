# Per-scene settings

A model opens with the settings made for it, and with the user's changes to them from the last time it was open. The
user's call: both a file shipped beside the model and the user folder, the user's on top; the ocean only for a model made
for the sea (its water line), the ground plane otherwise (done: the defaults and the water line's conditions).

## What there is

- The client's defaults (`gfx::Scene::Settings`, `ocean::kDefaultOcean`).
- A model's conditions (`windowedapplication::ModelConditions`, `ReadModelConditions`): variables inferred from the model,
  the research set's `conversion.yaml` (environment, exposure, tonemapper, no ground plane, solid transmission, pinhole
  lens), else its camera (the pinhole lens) and its water line (the ocean). Applied as the model opens under the process's
  variables (`ApplyModelConditions`, the autoload's lookup), and put back as another opens where the user hasn't changed
  them since (`ConditionsRecord`, `UndoModelConditions`).
- The ground, decided before the import because the plane's triangles are staged with the model (`ModelGround`,
  `AutoLoadGround`, `WishedGround`, which keeps an ocean the Environment window chose for the next model).
- The unit, remembered per model file in the user folder (`units.txt`, `RememberUnit`).
- A scene as variables: Copy Scene writes the settings that aren't the defaults, Paste Scene and the autoload apply them
  (`ui::ApplyPoseSettings`); docs/environment-variables.md marks each variable's scope (Scene, ...).

## The layers

Each model's settings are resolved as layers, each over the one before, all in the variables' vocabulary:

1. The client's defaults.
2. The model's: what is inferred (the conditions above), then its sidecar, which can say otherwise (`SPEEDO_OCEAN=0`
   beside a model with a water line).
3. The user's for that model, from the user folder.
4. The process's variables, which win over all, as now (the test scripts pin theirs).

The sidecar is `<model file name>.speedo` beside the model (`OceanPier.gltf.speedo`): a variable a line, `NAME=value`,
`#` comments, the Scene variables only (any other is reported and ignored); a path relative to the file. The same text
Copy Scene writes, one variable a line, so a scene set up in the client is saved as one by pasting.

The user's are `scenes.txt` in the user folder: a `[<model path>]` line, then its variables, a section a model (the empty
path: the scene with no model). `units.txt` folds into it (`SPEEDO_METERS_PER_UNIT`), read once to migrate.

## Steps

1. One table of the Scene variables: name, parse into the settings, format from them. `ApplyPoseSettings` and Copy Scene
   both go through it, so a setting added once is read, written, remembered and reset alike (now each is hand written in
   both places).
2. Layers 1 and 2: the sidecar read beside the inferred conditions into one list (`ModelConditions` becomes the model's
   layer); the ground decided from the resolved list before the import, as now.
3. Opening a model resets the Scene settings to the defaults and applies the layers (as Paste Scene's `resetMissing`), in
   place of putting back what the last model's conditions set: `ConditionsRecord`, `UndoModelConditions` and
   `WishedGround`'s sticky ocean go.
4. Layer 3: as the user changes a Scene setting with a model open, its value is kept for that model where it differs
   from layers 1 and 2 (so a changed sidecar still reaches the settings the user left alone), written when the model is
   closed, another opened, and at exit. The Environment window gets Reset to the scene's (clears the model's section).
   `SPEEDO_SCENE_MEMORY=0` skips reading and writing it (assettest and the other scripts set it, so a user folder used by
   hand doesn't change their captures).
5. Copy Scene writes what differs from layers 1 and 2; Paste Scene applies over them, as the autoload applies over the
   conditions now.

Tests: the layers' merge and both files' parsing called directly with made-up text (no client); one headless run of a
model with a sidecar and a user section, checking the log's resolved list.

## To decide

- Step 3 changes what carries over: a setting changed with one model open stays with that model, not the next one
  (today the user's changes carry on and only the conditions are put back). Whether some should follow the user instead
  (a preference over all scenes: the quality already does, the ground's pattern, the lens) and how that is shown.
- Whether the user's changes are kept as they are made, or only on asking (a Save scene settings button).
