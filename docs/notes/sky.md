# The sky

The default environment is a physically based model of Earth's atmosphere lit by the sun, with the moon and stars at night, plus aerial perspective and fog applied to the scene. The sun, moon and stars are placed from the time of day, latitude and date. Sky tables are computed by gpu kernels (`gfx::EnvironmentFilter`) and sampled by the backdrop, reflections and lighting. Shared definitions are in `sky.h` (used by `environment.slang` and the main layout) and `capi.h` (`SHADER_TYPES_ATMOSPHERE_*`).

## The sky: Earth's atmosphere and the time of day

The sky is the default environment (View > Environment > Physical Sky; used when `SPEEDO_AUTOLOAD_ENVIRONMENT` is unset). It follows Hillaire 2020, "A Scalable and Production Ready Sky and Atmosphere Rendering Technique": air (Rayleigh), aerosols (Mie, Cornette and Shanks phase function) and ozone absorption, with Bruneton's coefficients.

Tables and passes, all storage images made by `gfx::EnvironmentFilter`:

- **Transmittance** to the top of the atmosphere (Bruneton's mapping), and **multiple scattering** (Hillaire's isotropic approximation, serial loops because the tests run the kernels on the cpu). Both are made once.
- **Sky view** (`SHADER_TYPES_SKY_VIEW_TEXTURE`): the sky by angle from the zenith (rows concentrated near the horizon) and azimuth from the sun's, folded to 0 to 180 degrees since the sky is symmetric about the sun's vertical plane. The ground below the horizon is lit by the sun. Made at every redraw.
- **Panorama**: `EnvironmentSky` draws it from the sky view without the sun, and the usual prefilter runs on it as on a loaded file.
- **Backdrop and mirrors** sample the sky view (`SkyRadiance`) and add the sun's disk at its real angular radius, attenuated by the atmosphere (`EnvironmentData::skySunRadiance`).
- **Sky from the eye's altitude** (`ComputeSkyEyeView`, `SHADER_TYPES_SKY_EYE_VIEW_TEXTURE`): a sky view per split view at the eye's radius (`SkyViewUvFrom`, `SkyViewParametersFrom`), so the horizon dips correctly from high up. It is redrawn only when the altitude, sun or air changes.

### Settings and redraws

View > Environment > Environment... holds every environment setting in sections: Light (the physical sky or a panorama, Intensity, Rotation, Backdrop, the dominant lights), Sun (Time of Day, Advance Time, Time Speed, Latitude, Day of Year, Year, the sky with the model's lights), Air (Visibility, Aerial Perspective, Light Shafts) and Fog (below). The Environment menu has no settings of its own, only the window, the physical sky and the panorama browser. Variables: `SPEEDO_TIME_OF_DAY`, `SPEEDO_TIME_SPEED`, `SPEEDO_LATITUDE`, `SPEEDO_DAY_OF_YEAR`, `SPEEDO_YEAR`, `SPEEDO_VISIBILITY`, `SPEEDO_AERIAL_PERSPECTIVE`, `SPEEDO_LIGHT_SHAFTS`, `SPEEDO_FOG`, `SPEEDO_FOG_VISIBILITY`, `SPEEDO_FOG_HEIGHT`, `SPEEDO_FOG_COLOR`, `SPEEDO_FOG_ANISOTROPY`; Copy Scene writes them.

`Scene::UpdateSky` advances the time by real time and redraws the sky (fields, sky views, panorama, prefiltering) when the sun or moon has moved more than `kSkyRedrawAngle`. Between redraws only the sky fields are uploaded, every `kSkyUpdateAngle`, so disks and stars move smoothly.

### How clear the air is

Visibility (`SPEEDO_VISIBILITY=<km>`) is the meteorological visibility at the ground: Koschmieder's relation (a dark object keeps 2% contrast at the horizon, 3.912 over the extinction at 550 nm). It sets the aerosol density (`environment::SkyAerosols`, relative to Hillaire's at `kSkyDefaultVisibility`; none at `kSkyClearestVisibility`), carried in `EnvironmentData::skyAtmosphere` and applied by `SkyMediumAt` in the tables, sky view, sun transmittance and aerial perspective. A change redraws the sky and its lights.

### The sun

A directional light (`environment::SkySun`) of `SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE`, attenuated by `environment::SunTransmittance` (the same optical depth integrated in doubles on the cpu; `assettest` checks it against the table), zero below the horizon. `environment::SunDirection` places it: declination by day of year, hour angle by local solar time (15 degrees an hour from noon), +x east and -z north. Defaults: Paris, 21 June, 10:30.

### The moon, the stars and the night

- **Moon**: `environment::MoonAt` is a low precision ephemeris (leading terms of Schlyter and Meeus, from the days since J2000), with the hour angle from `LocalSiderealTime`; accurate to a degree or two. The year matters (`environment::CurrentYear` by default).
- **Light**: illuminance follows phase and elongation (`SHADER_TYPES_ATMOSPHERE_MOON_ILLUMINANCE`; `SHADER_TYPES_ATMOSPHERE_LUX` is a real lux). It is a directional light through the atmosphere (`environment::SkyMoon`) while the sun is below the horizon (`SkyLights`), with traced shadows. The air is lit by whichever is up (`FrameInputs::airLight`).
- **Sky**: `EnvironmentSkyView` draws a second sky view for the moon (`SHADER_TYPES_SKY_MOON_VIEW_TEXTURE`), added to the sun's in the panorama with a uniform night glow (`SHADER_TYPES_ATMOSPHERE_NIGHT_RADIANCE`: airglow and starlight).
- **Disk** (`SkyMoonDisk`): a Lambertian sphere lit by the sun, its mean radiance scaled by the lit share `(sin e - e cos e) / pi` for elongation e, so it reproduces the moon's illuminance.
- **Stars** (`SkyStars`): a hashed star field on the celestial sphere in an octahedral grid (`SHADER_TYPES_SKY_STAR_CELL_COUNT` cells a side), magnitudes -1.5 to 6.5 with more at fainter magnitudes, each a pixel wide Gaussian carrying its magnitude's illuminance. They are in the equatorial frame by latitude and local sidereal time, so the sky turns.
- **Exposure and vision**: auto exposure follows moonlight down (`kMoonlightStops`), and night vision is part of the look (`ViewData::scotopic`, `Scotopic` in `tonemap.slang`: a blue cast through the mesopic range, applied with the exposure before the tonemapper).

## Aerial perspective

`aerialperspective.slang` and `AerialPerspectiveData` (on by default with the sky; Light Shafts separately) compute the light the air scatters toward the eye and what it lets through, as in Hillaire's aerial perspective volume.

- **Volume**: per view, two RGBA16F 3D images (`gAerialPerspective`: in-scattering and colored transmittance) over the viewport, split views stacked along z. The first slice is at the eye, the second 1 m away, each later one a constant factor farther, to 200 km. `ComputeAerialPerspective` marches each cell's column through the sky's medium (`SkyScatteredLight`) with the eye at its altitude above the surface (the scene's lowest point, by the scene's unit), stopping where rays meet the surface (`groundReach`). A step's medium is the mean of the exponential layers over it (`SkyMediumAlong`).
- **Sun and shafts**: single scattering through the transmittance table; with shafts on, the sun is shadowed by its cascades, with steps jittered per cell by interleaved gradient noise that turns every frame. The nearer slices keep a history over frames (`gAerialPerspectiveHistory`, reprojected by `ViewData::previousViewProjection`, `kAerialPerspectiveHistoryBlend`) to average out the noise.
- **Multiple scattering**: from the indirect lighting's probes where they hold the air (`AerialPerspectiveAmbient`), else the sky's multiple scattering table.
- **Application**: `ComputeMain` applies the volume by depth to everything drawn (opaque color times transmittance plus light; blended layers through the air in front of them), except the backdrop (which has its own air), debug views and the voxel world. Glass (`ComputeTransmissionCopy`, `TransmittedLight`) and traced hits (`AerialPerspectiveBetween`) see the air too.

## Fog near the ground

Fog (on by default; `SPEEDO_FOG=0`, `SPEEDO_FOG_VISIBILITY=<km>`, `SPEEDO_FOG_HEIGHT=<m>`; `AerialPerspectiveData::fog`, `environment::kFogDefault*`) is a layer of haze and droplets above the sky's air, densest at the ground and falling off exponentially with height, defined by its ground visibility (Koschmieder's) and scale height. Its colour (`SPEEDO_FOG_COLOR`) is its albedo, what it scatters of the light it takes per channel, and its anisotropy (`SPEEDO_FOG_ANISOTROPY`) its phase's asymmetry (`AerialPerspectiveData::fogScattering`). Neither changes its extinction, so the lights' light through it and the voxels' kept light don't change with them.

It goes with any environment. Where the physical sky lights the scene its switch is `Settings::fog`, on by default. Elsewhere (a panorama, a uniform environment, the model's own outdoor lights: `Scene::IsSkyLighting`) it is `Settings::fogWithoutSky`, off by default since such light has its air already; `SPEEDO_FOG` sets both. The volume runs where either the sky's air (Aerial Perspective) or the fog is on (`FrameInputs::aerialPerspective`, `skyAir`, `skyLighting`). Without the sky its medium is the fog alone, lit by the strongest directional light in its colour (`AerialPerspectiveData::airColor`, no sky transmittance) and by the light around, its shafts from that light's shadow views.

- Within each view's reach (`AerialPerspectiveData::fogReach`: the scene's depth, at most `SHADER_TYPES_FOG_VOLUME_FAR`) it lives in its own near volume (`fogvolume.slang`, as Frostbite's and Unreal's volumetric fog), the aerial perspective's volume holding it only past the reach (`fogStart` in its march). `AerialPerspectiveAt` takes the near volume first, then the other behind it, so every reader of the air (the composite, glass, traced hits) sees both; the backdrop takes the near volume to its reach, then `FogToSky` from there (`FogToSkyFromEye`).
  - The volume is `SHADER_TYPES_FOG_VOLUME_WIDTH` by `_HEIGHT` cells per view and `_SLICE_COUNT` slices, about `_KNEE` meters apart near the eye and growing in proportion to the distance past it (`FogVolumeSlice`, `FogVolumeDistance`).
  - Fog Cull (`ComputeFogCull`) writes how far each cell's pixels see (the main depth's farthest over them) into the first slice of the frame's cells, which holds no fog.
  - Fog Scattering (`ComputeFogScattering`) lights each cell at a point of it turned every frame along the R3 sequence, and blends it with its reprojected history (`kFogHistoryBlend`), so the history gathers the cell's mean: the medium, the sun's light through the fog above (shadowed by its cascades where it casts shafts), the light around (the probes', else `FogAround`), the punctual lights (`FogLightsAt`) and the emitters, their inverse square no nearer than half the cell's width. A cell past what its pixels and its neighbours' see takes the sun unshadowed and the environment's light alone (what reflections read past a surface).
  - The emitters' candidates are shared by blocks of `SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE` cells across and a slice deep, offset every frame: `kFogBlockCandidateCount` points picked down the light tree at the block's middle (`EmitterPick`), each cell resampling one by its light there and tracing its shadow ray. Blocks a slice deep keep their errors from adding up along a pixel's ray; per-cell tree walks cost three times as much.
  - Fog Integrate (`ComputeFogIntegrate`) sums each cell's ray front to back (Hillaire 2015's integration) into `gFogVolume`: the light up to each slice and the transmittance.
- Past the near volume's reach it is marched with the air in `ComputeAerialPerspective`: added to extinction, and to scattering by its albedo, with its own phase (Cornette-Shanks at its anisotropy). Sunlight reaches a point through the layer above it (`FogDepthToSky`, Chapman's function at the horizon).
- Where probes do not hold the air, it is lit by the environment's prefiltered radiance along the ray mixed with the sky's and ground's mean (`skyAround`), standing in for multiple scattering. The forward share follows the anisotropy (`environment::FogForwardShare`): three quarters at the default, the phase's own share within 60 degrees elsewhere, scaled to match.
- The sky's tables do not include it: the backdrop and environment reflections take it in closed form per pixel (`FogToSky`, `FogDepthToGround`, `FogAround`).
- Lights' light comes through it too (`LightFog` in `LightFalloff`: the main pass, traced hits, scattering and the voxels' kept light, which is remade when the fog changes).
- The punctual lights scatter in it (`FogLightsAt`): the lights of the point's cluster (`ClusterLights` in the cell's view) but the air's own (`AerialPerspectiveData::airLight`), by their falloff and the fog along the way (`LightFalloff`), their shadow at the point (`AerialPerspectiveLightShadow`: the shadow views without a normal, one bilinear comparison as the sun's shafts) and the fog's phase. Every light where a cluster holds up to `kFogLightEveryCount`, else `kFogLightCandidateCount` of them at random, resampled by their unshadowed light there and the one kept shadowed; the history averages the picks. A light without shadow views scatters unshadowed, as its surfaces are lit.
- Past the near volume, within the scene's reach, the aerial perspective's march takes the lights at each step and the emitters a slice at a time (`FogEmittersAt`: points at the slice's middle, each resampled from `kFogEmitterCandidateCount` of the light tree's candidates and shadowed by a ray through the BVHs).
- The passes run before Reflection Trace and the main passes. `FogHall.gltf` is a test scene for shafts in dense fog; Bistro's exterior at night in a 0.1 km fog for the lamps' halos.
- Not yet: the emitters' light through it (to surfaces), the environment's irradiance through it, fog's own multiple scattering, fog in the sky's tables, fog banks and clouds (docs/volumetrics-plan.md).

## Not yet

Clouds, spreading the time of day's redraw cost over frames, the moon's bounce in indirect lighting, the moon's sky from the eye's altitude, earthshine and the maria, a star catalogue and the Milky Way.
