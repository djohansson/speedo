# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the captures beside it (<scene>.jpg, at the reference's size, JPEG quality 92). Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-12, commit 48bb3913.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| classroom2 | yes | 0.479 | 0.636 | -0.073 | 16.50 | 12.50 | GI 2.13, Reflection Trace 1.67, Composite 1.00 |
| cornell-caustic | yes | 0.474 | 0.475 | +0.074 | 15.01 | 7.53 | Main Transmissive 2.37, GI 0.67, GI Near Y 0.48 |
| crown | yes | 0.320 | 0.505 | -0.243 | 13.88 | 14.13 | Main Transmissive 2.72, GI 2.09, Upscale Accumulate 1.75 |
| kitchen | yes | 0.269 | 0.339 | -0.107 | 9.93 | 9.84 | GI Near Y 1.00, Main Visibility Classify 0.95, Composite 0.77 |
| living-room | yes | 0.256 | 0.316 | -0.058 | 8.33 | 9.68 | Main Visibility 1.06, GI 0.97, GI Near Y 0.91 |
| veach-ajar | yes | 0.249 | 0.268 | -0.180 | 12.81 | 6.99 | GI Near Y 1.03, Main Visibility 0.81, Main Transmissive 0.71 |
| bmw-m6 | yes | 0.245 | 0.284 | -0.087 | 5.17 | 10.85 | Main Visibility 1.79, Main Transmissive 1.15, Reflection Trace 1.10 |
| coffee-maker | yes | 0.240 | 0.283 | +0.098 | 8.17 | 11.10 | Main Transmissive 1.48, GI Near Y 1.07, Reflection Trace 0.96 |
| modern-hall | yes | 0.236 | 0.263 | -0.150 | 9.39 | 8.38 | GI Near Y 0.99, Main Visibility Classify 0.95, Main Visibility 0.76 |
| living-room-2 | yes | 0.226 | 0.274 | -0.131 | 9.18 | 9.82 | Main Visibility 1.17, GI 1.12, GI Near Y 1.00 |
| staircase | yes | 0.222 | 0.286 | -0.016 | 6.51 | 9.67 | GI 1.25, GI Near Y 1.02, Main Visibility 1.01 |
| classroom |  | 0.212 | 0.283 | +0.130 | 9.77 | 7.78 | GI Near Y 0.97, Main Visibility Classify 0.94, GI Near 0.73 |
| teapot-full | yes | 0.203 | 0.248 | +0.029 | 9.28 | 13.29 | Main Transmissive 7.08, GI Near Y 1.04, Main Visibility 0.83 |
| bathroom2 | yes | 0.183 | 0.215 | -0.069 | 9.06 | 9.09 | GI Near Y 1.03, Main Visibility Classify 0.95, Composite 0.67 |
| glass-of-water | yes | 0.170 | 0.298 | +0.016 | 9.43 | 20.24 | Main Transmissive 10.24, Reflection Trace 2.08, GI Near Y 1.03 |
| veach-bidir | yes | 0.166 | 0.181 | -0.075 | 4.90 | 5.50 | GI 0.62, GI Near Y 0.50, Main Visibility 0.43 |
| bathroom | yes | 0.165 | 0.279 | -0.017 | 8.29 | 10.19 | GI 1.31, GI Near Y 0.99, Main Visibility Classify 0.95 |
| veach-mis |  | 0.144 | 0.166 | +0.011 | 3.87 | 6.53 | GI Near Y 1.04, Main Visibility 0.68, GI Near X 0.60 |
| breakfast-room |  | 0.130 | 0.333 | -0.020 | 6.15 | 7.82 | GI Near Y 0.95, Main Visibility Classify 0.91, GI 0.72 |
| spaceship | yes | 0.115 | 0.157 | -0.056 | 2.40 | 10.72 | Main Transmissive 1.91, GI Near Y 1.01, Main Visibility Classify 0.95 |
| cornell-box |  | 0.103 | 0.111 | -0.073 | 2.00 | 4.74 | GI 0.91, GI Near Y 0.52, Main Visibility 0.42 |
| pontiac-gto | yes | 0.099 | 0.139 | -0.068 | 3.36 | 7.62 | GI Near Y 1.02, Main Visibility Classify 0.95, Main Transmissive 0.62 |
| vintage-car | yes | 0.095 | 0.141 | -0.053 | 3.23 | 10.59 | Main Transmissive 1.65, Main Visibility 1.26, GI Near Y 1.06 |
| dragon |  | 0.091 | 0.242 | +0.011 | 1.53 | 3.57 | GI 0.79, Upscale Accumulate 0.42, Composite 0.38 |
| house | yes | 0.070 | 0.129 | +0.027 | 4.60 | 5.36 | Composite 0.77, Upscale Accumulate 0.76, GI Near Y 0.55 |
| lamp | yes | 0.054 | 0.093 | -0.032 | 2.62 | 9.33 | GI Near Y 1.03, Main Visibility 0.95, Main Visibility Classify 0.92 |
| teapot |  | 0.045 | 0.050 | -0.035 | 2.92 | 7.42 | GI Near Y 1.06, Main Visibility Classify 0.95, Shadow Classify 0.75 |
| material-testball |  | 0.041 | 0.054 | -0.024 | 2.23 | 7.55 | GI Near Y 1.08, Main Visibility Classify 0.95, Shadow Classify 0.79 |
