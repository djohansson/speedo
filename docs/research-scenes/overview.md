# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the chart beside it (overview.jpg). Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-01, commit 0a3c6415.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| cornell-caustic | yes | 0.473 | 0.475 | +0.075 | 14.90 | 8.92 | Main Transmissive 4.47, GI 0.53, Main Visibility 0.45 |
| classroom2 | yes | 0.433 | 0.593 | -0.072 | 15.49 | 13.36 | Reflection Trace 3.59, GI 2.01, Main Visibility 1.12 |
| breakfast-room |  | 0.303 | 0.508 | -0.056 | 7.84 | 6.23 | Main Visibility Classify 0.91, GI 0.73, Main Visibility 0.56 |
| crown | yes | 0.286 | 0.457 | -0.189 | 12.84 | 19.72 | Main Transmissive 7.82, Reflection Trace 3.22, GI 2.26 |
| living-room | yes | 0.243 | 0.302 | -0.065 | 8.03 | 10.09 | Reflection Trace 2.13, Main Visibility 1.08, GI 0.99 |
| coffee-maker | yes | 0.241 | 0.276 | +0.109 | 8.16 | 14.57 | Main Transmissive 5.02, Reflection Trace 2.62, Main Visibility 1.04 |
| bmw-m6 | yes | 0.236 | 0.274 | -0.144 | 5.56 | 15.18 | Main Transmissive 4.51, Reflection Trace 3.77, Main Visibility 1.34 |
| classroom |  | 0.208 | 0.276 | +0.142 | 9.67 | 6.84 | Reflection Trace 1.28, Main Visibility Classify 0.94, Main Visibility 0.58 |
| teapot-full | yes | 0.207 | 0.252 | +0.015 | 9.53 | 23.19 | Main Transmissive 18.20, Main Visibility 0.81, Shadow Classify 0.76 |
| kitchen | yes | 0.207 | 0.271 | -0.079 | 7.99 | 10.37 | Reflection Trace 2.10, Main Transmissive 1.18, Main Visibility Classify 0.96 |
| staircase | yes | 0.189 | 0.250 | +0.001 | 6.11 | 10.06 | Reflection Trace 2.23, GI 1.43, Main Visibility Classify 0.96 |
| glass-of-water | yes | 0.177 | 0.305 | +0.006 | 9.61 | 66.70 | Main Transmissive 49.49, Reflection Trace 10.33, Main Visibility 0.60 |
| bathroom | yes | 0.176 | 0.292 | +0.016 | 9.04 | 11.87 | Reflection Trace 3.01, Main Transmissive 1.97, GI 1.28 |
| modern-hall | yes | 0.176 | 0.204 | -0.112 | 7.30 | 7.85 | Reflection Trace 1.13, GI 1.05, Main Visibility Classify 0.96 |
| living-room-2 | yes | 0.169 | 0.213 | -0.102 | 7.32 | 10.52 | Reflection Trace 2.66, GI 1.20, Main Visibility Classify 0.96 |
| vintage-car | yes | 0.143 | 0.189 | -0.121 | 4.63 | 15.24 | Main Transmissive 7.07, Reflection Trace 1.61, Main Visibility Classify 0.96 |
| veach-ajar | yes | 0.141 | 0.158 | -0.099 | 7.53 | 6.31 | Main Transmissive 1.79, Main Visibility 0.67, Composite 0.47 |
| veach-mis |  | 0.139 | 0.161 | +0.008 | 3.72 | 5.27 | Reflection Trace 0.97, Main Visibility 0.68, GI 0.46 |
| bathroom2 | yes | 0.134 | 0.166 | -0.030 | 6.98 | 8.51 | Reflection Trace 1.73, Main Visibility Classify 0.96, Main Visibility 0.78 |
| spaceship | yes | 0.117 | 0.164 | -0.037 | 2.65 | 14.76 | Main Transmissive 5.13, Reflection Trace 2.18, GI 1.23 |
| pontiac-gto | yes | 0.113 | 0.155 | -0.076 | 3.48 | 10.11 | Main Transmissive 3.94, Main Visibility Classify 0.96, Reflection Trace 0.83 |
| veach-bidir | yes | 0.077 | 0.098 | -0.020 | 2.73 | 6.11 | GI 0.49, Main Visibility 0.43, Main Transmissive 0.31 |
| house | yes | 0.077 | 0.142 | -0.015 | 4.97 | 4.90 | Main Transmissive 1.10, Prepass 0.42, Composite 0.41 |
| dragon |  | 0.076 | 0.220 | +0.013 | 1.46 | 3.15 | GI 0.77, Upscale Accumulate 0.31, Composite 0.29 |
| lamp | yes | 0.066 | 0.109 | -0.021 | 2.88 | 8.35 | Main Visibility 0.94, Reflection Trace 0.93, Main Visibility Classify 0.93 |
| teapot |  | 0.063 | 0.069 | -0.047 | 4.03 | 5.56 | Main Visibility Classify 0.96, Shadow Classify 0.75, Main Visibility 0.63 |
| material-testball |  | 0.063 | 0.074 | -0.039 | 3.08 | 5.80 | Main Visibility Classify 0.96, Shadow Classify 0.79, Main Visibility 0.64 |
| cornell-box |  | 0.058 | 0.065 | -0.030 | 1.14 | 3.85 | GI 0.81, Main Visibility 0.44, Upscale Accumulate 0.31 |
