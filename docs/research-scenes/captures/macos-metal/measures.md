# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the captures beside it (<scene>.jpg, at the reference's size, JPEG quality 92). Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-23, commit e0c62fae7.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| cornell-caustic | yes | 0.474 | 0.476 | +0.074 | 15.02 | 41.80 | Main Transmissive 16.97, GI 9.86, Emitter Caustics 2.22 |
| classroom2 | yes | 0.474 | 0.632 | -0.072 | 16.43 | 57.04 | Shadow Classify 14.46, GI 14.22, GI Near 7.17 |
| crown | yes | 0.318 | 0.504 | -0.242 | 13.86 | 73.76 | Main Transmissive 27.28, GI 14.46, Reflection Trace 4.98 |
| kitchen | yes | 0.275 | 0.345 | -0.111 | 10.15 | 43.53 | GI 8.04, Main Transmissive 5.07, GI Near 3.78 |
| bmw-m6 | yes | 0.258 | 0.298 | -0.089 | 5.30 | 59.35 | Shadow Classify 16.44, Main Transmissive 7.88, GI Near 7.25 |
| living-room | yes | 0.253 | 0.314 | -0.059 | 8.28 | 48.96 | Shadow Classify 11.96, Main Transmissive 8.44, GI Near 5.97 |
| veach-ajar | yes | 0.252 | 0.272 | -0.182 | 13.02 | 35.27 | Main Transmissive 8.69, GI Near Reuse 3.31, GI 3.20 |
| coffee-maker | yes | 0.240 | 0.284 | +0.100 | 8.21 | 51.52 | Main Transmissive 10.90, GI 9.26, Reflection Trace 4.44 |
| modern-hall | yes | 0.238 | 0.264 | -0.151 | 9.45 | 34.33 | GI 6.15, GI Near Reuse 3.30, Main Visibility 3.20 |
| classroom |  | 0.229 | 0.296 | +0.159 | 10.48 | 36.79 | Shadow Classify 12.73, GI Near 9.12, GI Near Reuse 4.79 |
| living-room-2 | yes | 0.227 | 0.274 | -0.133 | 9.21 | 45.65 | GI 10.23, GI Near Reuse 4.51, Reflection Trace 4.48 |
| staircase | yes | 0.222 | 0.287 | -0.015 | 6.49 | 43.21 | GI 11.65, GI Near Reuse 3.65, Reflection Trace 3.46 |
| teapot-full | yes | 0.203 | 0.248 | +0.032 | 9.35 | 68.77 | Main Transmissive 43.27, Shadow Classify 10.22, GI Near Reuse 4.14 |
| bathroom2 | yes | 0.181 | 0.214 | -0.068 | 9.03 | 39.85 | GI 7.71, GI Near Reuse 3.62, GI Near 3.40 |
| glass-of-water | yes | 0.169 | 0.298 | +0.016 | 9.43 | 134.11 | Main Transmissive 76.40, Reflection Trace 15.28, GI 9.25 |
| bathroom | yes | 0.169 | 0.282 | -0.018 | 8.36 | 44.29 | GI 9.12, Reflection Trace 5.04, GI Near 3.76 |
| veach-bidir | yes | 0.158 | 0.173 | -0.070 | 4.68 | 28.73 | GI 9.32, Main Transmissive 2.71, Emitter Caustics 2.40 |
| veach-mis |  | 0.143 | 0.164 | +0.010 | 3.84 | 28.25 | GI 4.00, GI Near Reuse 3.43, GI Near Temporal 3.00 |
| breakfast-room |  | 0.126 | 0.330 | -0.017 | 6.11 | 36.72 | Shadow Classify 12.34, GI Near 6.91, GI Near Reuse 6.23 |
| spaceship | yes | 0.108 | 0.151 | -0.054 | 2.35 | 48.13 | Main Transmissive 10.76, GI 10.45, GI Near 3.68 |
| cornell-box |  | 0.096 | 0.103 | -0.065 | 1.86 | 22.24 | GI 8.49, GI Near Reuse 2.05, GI Near Temporal 2.04 |
| dragon |  | 0.091 | 0.242 | +0.011 | 1.53 | 16.84 | GI 6.33, Shadow Classify 2.82, GI Near Reuse 1.41 |
| pontiac-gto | yes | 0.091 | 0.131 | -0.060 | 3.15 | 30.26 | Main Transmissive 3.81, GI Near Temporal 3.05, GI Near 3.00 |
| vintage-car | yes | 0.091 | 0.139 | -0.048 | 3.18 | 57.73 | Shadow Classify 19.25, Main Transmissive 16.08, GI Near 8.85 |
| house | yes | 0.069 | 0.129 | +0.027 | 4.61 | 24.67 | Shadow Classify 6.61, GI Near 3.87, GI Near Reuse 2.75 |
| lamp | yes | 0.055 | 0.094 | -0.033 | 2.65 | 37.05 | Shadow Denoise Y 5.37, Main Transmissive 3.98, Main Visibility 3.56 |
| teapot |  | 0.041 | 0.047 | -0.031 | 2.83 | 32.10 | Shadow Classify 16.00, GI Near Reuse 7.02, GI Near 5.55 |
| material-testball |  | 0.038 | 0.051 | -0.020 | 2.12 | 33.40 | Shadow Classify 17.05, GI Near Reuse 7.23, GI Near 6.06 |
