# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the captures beside it (<scene>.jpg, at the reference's size, JPEG quality 92). Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-10, commit 64541cc7b.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| classroom2 | yes | 0.478 | 0.630 | -0.076 | 16.30 | 73.45 | Reflection Trace 17.80, Shadow Classify 16.05, GI 14.32 |
| cornell-caustic | yes | 0.474 | 0.475 | +0.074 | 15.01 | 38.86 | Main Transmissive 13.86, GI 9.70, GI Near Temporal 2.06 |
| crown | yes | 0.293 | 0.461 | -0.199 | 12.73 | 83.56 | Main Transmissive 26.82, GI 14.94, Reflection Trace 13.38 |
| kitchen | yes | 0.275 | 0.343 | -0.115 | 10.07 | 51.35 | Reflection Trace 9.14, GI 8.07, Main Transmissive 4.87 |
| bmw-m6 | yes | 0.254 | 0.294 | -0.086 | 5.26 | 74.59 | Reflection Trace 20.02, Shadow Classify 17.53, Main Transmissive 7.68 |
| living-room | yes | 0.253 | 0.312 | -0.060 | 8.21 | 60.59 | Shadow Classify 12.92, Reflection Trace 12.39, Main Transmissive 8.37 |
| veach-ajar | yes | 0.251 | 0.271 | -0.181 | 12.95 | 37.23 | Main Transmissive 8.51, GI Near Y 3.30, GI Near Reuse 3.25 |
| coffee-maker | yes | 0.241 | 0.270 | +0.098 | 7.95 | 55.08 | Reflection Trace 10.23, Main Transmissive 9.42, GI 9.30 |
| modern-hall | yes | 0.233 | 0.263 | -0.149 | 9.44 | 37.71 | GI 6.08, Reflection Trace 4.55, GI Near Y 3.49 |
| living-room-2 | yes | 0.227 | 0.274 | -0.133 | 9.20 | 57.10 | Reflection Trace 13.98, GI 10.30, GI Near Reuse 4.45 |
| staircase | yes | 0.222 | 0.285 | -0.017 | 6.41 | 52.41 | GI 11.50, Reflection Trace 11.00, GI Near Reuse 3.57 |
| classroom |  | 0.216 | 0.284 | +0.141 | 9.92 | 45.82 | Shadow Classify 13.18, Reflection Trace 9.83, GI Near 9.18 |
| teapot-full | yes | 0.203 | 0.248 | +0.032 | 9.35 | 69.54 | Main Transmissive 42.14, Shadow Classify 11.29, GI Near Reuse 4.02 |
| bathroom | yes | 0.181 | 0.297 | -0.005 | 8.91 | 54.82 | Reflection Trace 14.68, GI 8.94, GI Near Y 3.93 |
| glass-of-water | yes | 0.178 | 0.306 | +0.005 | 9.65 | 171.85 | Main Transmissive 74.61, Reflection Trace 55.99, GI 9.23 |
| bathroom2 | yes | 0.178 | 0.210 | -0.063 | 8.82 | 47.02 | Reflection Trace 8.54, GI 7.80, GI Near Reuse 3.54 |
| veach-bidir | yes | 0.157 | 0.173 | -0.070 | 4.68 | 29.73 | GI 9.25, Main Transmissive 2.60, Emitter Caustics 2.38 |
| veach-mis |  | 0.143 | 0.164 | +0.009 | 3.85 | 33.44 | Reflection Trace 5.19, GI 4.01, GI Near Reuse 3.39 |
| breakfast-room |  | 0.127 | 0.329 | -0.018 | 6.09 | 40.76 | Shadow Classify 12.61, GI Near 6.96, GI Near Reuse 6.35 |
| spaceship | yes | 0.107 | 0.149 | -0.059 | 2.29 | 54.19 | Main Transmissive 10.40, GI 10.34, Reflection Trace 7.37 |
| cornell-box |  | 0.096 | 0.103 | -0.065 | 1.86 | 23.09 | GI 8.42, GI Near Temporal 2.08, GI Near Reuse 2.04 |
| dragon |  | 0.091 | 0.242 | +0.011 | 1.53 | 17.52 | GI 6.34, Shadow Classify 2.83, Shadow Denoise X 1.46 |
| pontiac-gto | yes | 0.090 | 0.127 | -0.069 | 3.04 | 33.37 | Reflection Trace 3.79, Main Transmissive 3.60, GI Near Y 3.42 |
| vintage-car | yes | 0.090 | 0.138 | -0.047 | 3.14 | 62.15 | Shadow Classify 20.16, Main Transmissive 16.09, GI Near 8.81 |
| house | yes | 0.070 | 0.129 | +0.027 | 4.62 | 26.28 | Shadow Classify 6.71, GI Near 3.92, GI Near X 2.94 |
| lamp | yes | 0.055 | 0.094 | -0.033 | 2.64 | 40.80 | Shadow Denoise Y 4.36, Main Transmissive 3.92, Main Visibility 3.60 |
| teapot |  | 0.041 | 0.046 | -0.030 | 2.79 | 34.14 | Shadow Classify 16.70, GI Near Reuse 6.95, GI Near 5.53 |
| material-testball |  | 0.035 | 0.048 | -0.020 | 2.02 | 35.67 | Shadow Classify 17.86, GI Near Reuse 7.19, GI Near 6.14 |
