# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the captures beside it (<scene>.jpg, at the reference's size, JPEG quality 92). Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-08, commit cbbc50af7.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission) ran with `SPEEDO_GLASS_SURFACE_COUNT=15`, `SPEEDO_REFLECTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_REFRACTION_METAL_BOUNCE_COUNT=3`, `SPEEDO_GLASS_REFLECTIONS=1`, for the references' look rather than the defaults' cost, in their frame times too.

| Scene | Glass | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---|---:|---:|---:|---:|---:|---|
| classroom2 | yes | 0.493 | 0.644 | -0.091 | 16.59 | 72.16 | Reflection Trace 18.22, Shadow Classify 14.34, GI 14.28 |
| cornell-caustic | yes | 0.475 | 0.476 | +0.074 | 15.00 | 39.14 | Main Transmissive 14.45, GI 9.71, GI Near Temporal 3.58 |
| crown | yes | 0.288 | 0.453 | -0.192 | 12.61 | 82.48 | Main Transmissive 26.51, GI 14.36, Reflection Trace 13.56 |
| bmw-m6 | yes | 0.280 | 0.319 | -0.104 | 5.55 | 71.86 | Reflection Trace 20.04, Shadow Classify 14.59, Main Transmissive 7.71 |
| living-room | yes | 0.260 | 0.320 | -0.078 | 8.42 | 59.79 | Reflection Trace 13.01, Shadow Classify 11.23, Main Transmissive 8.38 |
| kitchen | yes | 0.248 | 0.314 | -0.110 | 9.29 | 50.60 | Reflection Trace 9.26, GI 7.95, GI Near Temporal 6.02 |
| coffee-maker | yes | 0.245 | 0.274 | +0.101 | 8.03 | 54.28 | Reflection Trace 10.27, Main Transmissive 9.48, GI 9.29 |
| classroom |  | 0.216 | 0.268 | +0.172 | 9.74 | 44.15 | Shadow Classify 11.77, Reflection Trace 9.89, GI Near 9.23 |
| staircase | yes | 0.208 | 0.271 | -0.013 | 6.31 | 51.87 | GI 11.52, Reflection Trace 11.34, GI Near Temporal 5.91 |
| living-room-2 | yes | 0.208 | 0.251 | -0.132 | 8.56 | 55.88 | Reflection Trace 14.48, GI 10.21, GI Near Temporal 6.02 |
| teapot-full | yes | 0.207 | 0.251 | +0.013 | 9.52 | 68.91 | Main Transmissive 41.85, Shadow Classify 10.60, GI Near Temporal 5.78 |
| modern-hall | yes | 0.205 | 0.234 | -0.133 | 8.44 | 37.26 | GI 6.06, GI Near Temporal 5.88, Reflection Trace 4.69 |
| veach-ajar | yes | 0.193 | 0.213 | -0.139 | 10.21 | 36.61 | Main Transmissive 8.42, GI Near Temporal 5.85, GI Near Y 3.22 |
| bathroom | yes | 0.181 | 0.298 | +0.002 | 9.11 | 54.25 | Reflection Trace 14.75, GI 8.97, GI Near Temporal 6.03 |
| glass-of-water | yes | 0.177 | 0.305 | +0.006 | 9.61 | 171.01 | Main Transmissive 73.13, Reflection Trace 55.86, GI 9.59 |
| pontiac-gto | yes | 0.174 | 0.216 | -0.118 | 4.85 | 33.25 | GI Near Temporal 5.89, Reflection Trace 3.82, Main Transmissive 3.64 |
| bathroom2 | yes | 0.152 | 0.183 | -0.047 | 7.74 | 46.55 | Reflection Trace 8.86, GI 7.83, GI Near Temporal 5.92 |
| breakfast-room |  | 0.150 | 0.352 | -0.025 | 6.35 | 38.02 | Shadow Classify 10.12, GI Near 6.93, GI Near Temporal 6.29 |
| veach-mis |  | 0.149 | 0.170 | +0.009 | 3.95 | 32.51 | GI Near Temporal 5.79, Reflection Trace 5.00, GI 4.05 |
| spaceship | yes | 0.145 | 0.184 | -0.076 | 2.65 | 53.66 | Main Transmissive 10.56, GI 10.36, Reflection Trace 7.53 |
| veach-bidir | yes | 0.132 | 0.147 | -0.061 | 4.10 | 29.28 | GI 9.27, GI Near Temporal 3.73, Main Transmissive 2.63 |
| vintage-car | yes | 0.117 | 0.165 | -0.079 | 3.89 | 59.35 | Shadow Classify 17.10, Main Transmissive 16.46, GI Near 9.01 |
| dragon |  | 0.094 | 0.247 | +0.004 | 1.55 | 16.82 | GI 6.35, Shadow Classify 2.52, GI Near Temporal 1.96 |
| cornell-box |  | 0.085 | 0.093 | -0.056 | 1.64 | 22.88 | GI 8.42, GI Near Temporal 3.62, GI Near Y 1.75 |
| house | yes | 0.058 | 0.126 | +0.003 | 4.42 | 25.07 | Shadow Classify 6.58, GI Near 4.03, GI Near Temporal 3.98 |
| teapot |  | 0.057 | 0.062 | -0.045 | 3.55 | 31.12 | Shadow Classify 13.63, GI Near Temporal 6.02, GI Near 5.61 |
| lamp | yes | 0.054 | 0.092 | -0.031 | 2.60 | 40.06 | GI Near Temporal 5.67, Shadow Denoise Y 3.90, Main Transmissive 3.85 |
| material-testball |  | 0.052 | 0.064 | -0.035 | 2.64 | 32.50 | Shadow Classify 14.99, GI Near 6.38, GI Near Temporal 6.08 |
