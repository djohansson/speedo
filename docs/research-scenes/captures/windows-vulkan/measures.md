# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the captures beside it (<scene>.jpg, at the reference's size, JPEG quality 92). Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-05, commit 945ef2d5.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| cornell-caustic | yes | 0.473 | 0.475 | +0.075 | 14.90 | 8.26 | Main Transmissive 4.01, GI 0.61, Main Visibility 0.46 |
| classroom2 | yes | 0.430 | 0.583 | -0.079 | 15.07 | 14.41 | Reflection Trace 4.89, GI 2.30, Composite 1.06 |
| breakfast-room |  | 0.304 | 0.509 | -0.056 | 7.84 | 6.19 | Main Visibility Classify 0.91, GI 0.89, Main Visibility 0.60 |
| crown | yes | 0.281 | 0.447 | -0.189 | 12.52 | 16.59 | Main Transmissive 5.52, Reflection Trace 2.76, GI 2.24 |
| bmw-m6 | yes | 0.256 | 0.295 | -0.136 | 5.81 | 13.48 | Main Transmissive 3.71, Reflection Trace 3.42, Main Visibility 1.77 |
| living-room | yes | 0.240 | 0.298 | -0.062 | 7.95 | 9.68 | Reflection Trace 2.16, GI 1.11, Main Visibility 1.09 |
| coffee-maker | yes | 0.238 | 0.269 | +0.102 | 7.99 | 13.89 | Main Transmissive 4.66, Reflection Trace 2.44, Main Visibility 1.03 |
| teapot-full | yes | 0.207 | 0.252 | +0.015 | 9.53 | 17.38 | Main Transmissive 13.05, Main Visibility 0.86, Shadow Classify 0.77 |
| classroom |  | 0.200 | 0.265 | +0.135 | 9.19 | 6.81 | Reflection Trace 1.47, Main Visibility Classify 0.94, Main Visibility 0.59 |
| kitchen | yes | 0.199 | 0.264 | -0.080 | 7.76 | 9.63 | Reflection Trace 1.97, Composite 0.96, Main Visibility Classify 0.95 |
| staircase | yes | 0.188 | 0.249 | +0.000 | 6.04 | 9.39 | Reflection Trace 2.18, GI 1.31, Main Visibility 0.99 |
| glass-of-water | yes | 0.177 | 0.305 | +0.006 | 9.61 | 61.61 | Main Transmissive 47.61, Reflection Trace 8.04, Main Visibility 0.62 |
| bathroom | yes | 0.175 | 0.290 | +0.015 | 8.97 | 10.81 | Reflection Trace 2.86, Main Transmissive 1.54, GI 1.27 |
| modern-hall | yes | 0.174 | 0.202 | -0.111 | 7.26 | 7.04 | Reflection Trace 1.03, Main Visibility Classify 0.95, GI 0.85 |
| living-room-2 | yes | 0.169 | 0.213 | -0.102 | 7.31 | 9.71 | Reflection Trace 2.55, Main Visibility 1.12, GI 1.09 |
| vintage-car | yes | 0.141 | 0.188 | -0.118 | 4.61 | 13.18 | Main Transmissive 5.80, Reflection Trace 1.40, Main Visibility 1.23 |
| veach-ajar | yes | 0.141 | 0.158 | -0.099 | 7.51 | 5.80 | Main Transmissive 1.42, Main Visibility 0.82, GI 0.54 |
| veach-mis |  | 0.139 | 0.161 | +0.007 | 3.72 | 5.20 | Reflection Trace 0.99, Main Visibility 0.71, GI 0.47 |
| bathroom2 | yes | 0.134 | 0.166 | -0.030 | 6.98 | 8.14 | Reflection Trace 1.68, Main Visibility 1.52, Main Visibility Classify 0.95 |
| pontiac-gto | yes | 0.113 | 0.154 | -0.077 | 3.46 | 8.26 | Main Transmissive 2.80, Main Visibility Classify 0.95, Main Visibility 0.92 |
| spaceship | yes | 0.109 | 0.151 | -0.060 | 2.31 | 12.36 | Main Transmissive 4.22, Reflection Trace 1.85, GI 0.97 |
| veach-bidir | yes | 0.077 | 0.097 | -0.020 | 2.71 | 4.60 | GI 0.56, Main Visibility 0.45, Upscale Accumulate 0.33 |
| house | yes | 0.077 | 0.142 | -0.015 | 4.97 | 4.63 | Main Transmissive 0.92, Composite 0.74, Upscale Accumulate 0.73 |
| dragon |  | 0.076 | 0.220 | +0.013 | 1.46 | 3.11 | GI 0.80, Upscale Accumulate 0.32, Composite 0.28 |
| teapot |  | 0.063 | 0.069 | -0.047 | 4.03 | 5.44 | Main Visibility Classify 0.95, Shadow Classify 0.76, Main Visibility 0.67 |
| material-testball |  | 0.063 | 0.074 | -0.039 | 3.08 | 5.51 | Main Visibility Classify 0.95, Shadow Classify 0.80, Main Visibility 0.68 |
| lamp | yes | 0.059 | 0.096 | -0.020 | 2.70 | 8.09 | Main Visibility 1.42, Main Visibility Classify 0.92, Reflection Trace 0.89 |
| cornell-box |  | 0.058 | 0.065 | -0.030 | 1.14 | 3.68 | GI 0.88, Main Visibility 0.45, Upscale Accumulate 0.33 |
