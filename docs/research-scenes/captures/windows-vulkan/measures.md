# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the captures beside it (<scene>.jpg, at the reference's size, JPEG quality 92). Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-12, commit 0a0a7aac.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| classroom2 | yes | 0.483 | 0.635 | -0.078 | 16.38 | 16.49 | Reflection Trace 5.66, GI 2.17, Composite 1.05 |
| cornell-caustic | yes | 0.473 | 0.475 | +0.074 | 15.00 | 7.42 | Main Transmissive 2.21, GI 0.68, GI Near Y 0.48 |
| crown | yes | 0.295 | 0.462 | -0.201 | 12.75 | 15.87 | Main Transmissive 2.73, Reflection Trace 2.70, GI 2.11 |
| kitchen | yes | 0.269 | 0.338 | -0.111 | 9.87 | 11.18 | Reflection Trace 2.00, GI Near Y 1.00, Main Visibility Classify 0.95 |
| living-room | yes | 0.256 | 0.315 | -0.059 | 8.26 | 11.17 | Reflection Trace 2.15, Main Visibility 1.05, GI 0.97 |
| veach-ajar | yes | 0.249 | 0.268 | -0.180 | 12.81 | 7.12 | GI Near Y 1.03, Main Visibility 0.82, Main Transmissive 0.71 |
| bmw-m6 | yes | 0.242 | 0.281 | -0.084 | 5.13 | 13.29 | Reflection Trace 3.58, Main Visibility 1.80, Main Transmissive 1.15 |
| coffee-maker | yes | 0.240 | 0.269 | +0.097 | 7.91 | 12.28 | Reflection Trace 2.44, Main Transmissive 1.32, GI Near Y 1.07 |
| modern-hall | yes | 0.230 | 0.260 | -0.148 | 9.33 | 8.96 | Reflection Trace 1.04, GI Near Y 1.00, Main Visibility Classify 0.95 |
| living-room-2 | yes | 0.226 | 0.273 | -0.130 | 9.16 | 11.65 | Reflection Trace 2.59, Main Visibility 1.18, GI 1.10 |
| staircase | yes | 0.223 | 0.285 | -0.018 | 6.43 | 11.20 | Reflection Trace 2.14, GI 1.32, GI Near Y 1.02 |
| teapot-full | yes | 0.203 | 0.248 | +0.029 | 9.28 | 13.32 | Main Transmissive 7.06, GI Near Y 1.03, Main Visibility 0.82 |
| classroom |  | 0.201 | 0.271 | +0.117 | 9.26 | 8.82 | Reflection Trace 1.48, GI Near Y 0.97, Main Visibility Classify 0.94 |
| glass-of-water | yes | 0.179 | 0.307 | +0.004 | 9.66 | 26.07 | Main Transmissive 10.22, Reflection Trace 7.88, GI Near Y 1.03 |
| bathroom2 | yes | 0.178 | 0.210 | -0.064 | 8.82 | 10.23 | Reflection Trace 1.64, GI Near Y 1.03, Main Visibility Classify 0.95 |
| bathroom | yes | 0.177 | 0.294 | -0.005 | 8.84 | 12.17 | Reflection Trace 2.98, GI 1.32, GI Near Y 0.98 |
| veach-bidir | yes | 0.166 | 0.181 | -0.075 | 4.89 | 5.60 | GI 0.62, GI Near Y 0.50, Main Visibility 0.43 |
| veach-mis |  | 0.144 | 0.166 | +0.010 | 3.87 | 7.27 | GI Near Y 1.04, Reflection Trace 1.02, Main Visibility 0.68 |
| breakfast-room |  | 0.131 | 0.332 | -0.020 | 6.13 | 8.18 | GI Near Y 0.95, Main Visibility Classify 0.91, GI 0.72 |
| spaceship | yes | 0.114 | 0.155 | -0.061 | 2.34 | 11.92 | Main Transmissive 1.92, Reflection Trace 1.85, GI Near Y 1.02 |
| cornell-box |  | 0.103 | 0.111 | -0.073 | 2.00 | 4.78 | GI 0.91, GI Near Y 0.52, Main Visibility 0.43 |
| pontiac-gto | yes | 0.098 | 0.135 | -0.074 | 3.24 | 7.98 | GI Near Y 1.02, Main Visibility Classify 0.95, Main Visibility 0.89 |
| vintage-car | yes | 0.094 | 0.141 | -0.052 | 3.20 | 11.24 | Main Transmissive 1.66, Reflection Trace 1.47, Main Visibility 1.21 |
| dragon |  | 0.091 | 0.242 | +0.011 | 1.53 | 3.64 | GI 0.80, Upscale Accumulate 0.42, Composite 0.38 |
| house | yes | 0.070 | 0.129 | +0.027 | 4.60 | 5.45 | Composite 0.76, Upscale Accumulate 0.76, GI Near Y 0.55 |
| lamp | yes | 0.054 | 0.093 | -0.032 | 2.61 | 9.88 | GI Near Y 1.02, Main Visibility 0.94, Main Visibility Classify 0.92 |
| teapot |  | 0.044 | 0.049 | -0.034 | 2.87 | 7.50 | GI Near Y 1.06, Main Visibility Classify 0.95, Shadow Classify 0.75 |
| material-testball |  | 0.038 | 0.051 | -0.023 | 2.13 | 7.66 | GI Near Y 1.08, Main Visibility Classify 0.95, Shadow Classify 0.79 |
