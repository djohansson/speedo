# ReGIR plan: the emitters' reservoirs in a world grid

The emitters' light at a point that isn't a traced pixel is sampled by walking the light tree (`EmitterPick`) for each candidate, two importances a level and an emission read a candidate. That covers the surface cache's rays' hits (`GiHitEmitters`, `kGiCacheEmitterCandidateCount` candidates) and the voxels' samples (`EmitterVoxelIrradiance`). The final gather's hits don't sample at all: they take their voxel's kept emitter light (`GiKeptIrradiance`), which is smooth but a mean over the voxel's surface and the directions the light came from. Sampled at the gather's hits, the emitters cost 0.10 to 0.23 ms more of GI Near for a little more accuracy (kitchen 0.208 stops blurred to 0.199; `kGiHitEmittersSampled` in gi.slang).

ReGIR (Boksansky et al. 2021, "Rendering many lights with grid-based reservoirs") builds a few emitter reservoirs per cell of a world grid each frame, from the light tree's candidates in the cell. A point then draws its candidates from its cell's reservoirs, a read each and no walk, and resamples them by its own target. The same cells are where volumetric light scattering takes its lights from (docs/volumetrics-plan.md). This is the first of the reservoir variants planned after ReSTIR GI: ReGIR, then the volumetrics, ReSTIR FG for the caustics, ReSTIR PT for rough reflections and refractions.

Status: parked on the branch `regir` (the grid's kernel and a point's draw written, not yet built), with ReSTIR GI on `restir-gris`: the reservoir variants stay on branches until they show better than what they replace (the user's call), the volumetrics go ahead on master. Step 0's light and noise measured, its time not yet. With the gather's hits sampling the tree's emitter points instead of their voxels' kept light (researchcompare, 300 frames; blurred stops, light ratio, the frames' blotches): kitchen 0.206 to 0.198, -0.077 to -0.069, 0.0019 to 0.0023; living-room-2 0.169 to 0.159, -0.102 to -0.082, 0.0016 to 0.0019; modern-hall 0.174 to 0.165, -0.111 to -0.100, 0.0008 to 0.0010; bathroom 0.177 to 0.176, +0.016 to +0.018, 0.0022 to 0.0025. More accurate and noisier: the grid has to keep the accuracy with less noise and time.

## The structure

- **Cells**: the probes' cells of the clipmap's clips, 8 voxels a side (11 a side in a clip of 88 voxels), so the grid follows the clips. A cell's reservoirs are made again every frame, so a scroll moves nothing.
- **A cell's reservoirs**: K of them (16 to start), each an emitter point (triangle, barycentrics) and its contribution weight, resampled from C candidates the light tree picks for a random point of the cell. The tree's importance without the receiver's normal, as the voxels' (`EmitterVoxelLight`).
- **The cell's target**: the emitted luminance by the emitter's cosine toward the cell's point, floored so that an emitter facing away from that point but toward some point of the cell is not left out, over the squared distance, no nearer than the cell's size. The receiver's cosine is the point's.
- **A point's draw**: its cell in the finest clip holding it, N of the cell's K reservoirs (2 to 4) as candidates, each weighed by its target at the point (with the point's normal) times its contribution weight. One is chosen and shadowed by a ray, as now.
- **What the cell can't give**: a tree candidate at the point beside the cell's, weighed against them by generalized resampled importance sampling, if the grid alone measurably loses light (judged in step 2).

## How it is judged

- **Light**: researchcompare's light ratio and blurred measure against the references, in the scenes with many emitters (kitchen, living-room-2, modern-hall, bathroom) and Bistro at night.
- **Noise**: the frames' blotches (the band-passed difference of consecutive captures, as the ReSTIR GI work measured).
- **Time**: GI Near, the GI pass (the cache's rays) and the grid's own pass, interleaved runs at 2560x1440 balanced.

## The steps

0. **Baseline**: the scenes above with the gather's hits on their voxels' kept light and with their own tree samples (`kGiHitEmittersSampled` in the gather), light, noise and time.
1. **The grid**: an Emitter Grid pass before the indirect lighting's, and a debug view of a cell's reservoirs' irradiance. Its time.
2. **The surface cache's rays** draw from the grid (`GiHitEmitters`): the same light as the tree's candidates, less time.
3. **The final gather's hits** sample the emitters from the grid: against the kept light, light, noise and time. On by default if more accurate for little time.
4. **The punctual lights** in the grid, if a scene has many: today each hit weighs every light (`GiHitIrradiance`).
5. **Volumetric scattering** takes its lights from the grid (docs/volumetrics-plan.md).
