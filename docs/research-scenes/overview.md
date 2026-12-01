# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the chart beside it (overview.jpg). Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-01, commit c102be2c.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.

| Scene | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---:|---:|---:|---:|---:|---|
| cornell-caustic | 0.481 | 0.484 | +0.071 | 15.07 | 7.69 | Main Transmissive 3.61, GI 0.66, Main Visibility 0.44 |
| breakfast-room | 0.304 | 0.511 | -0.056 | 7.86 | 6.00 | Main Visibility Classify 0.91, GI 0.72, Main Visibility 0.56 |
| crown | 0.292 | 0.454 | -0.204 | 12.90 | 11.88 | Main Transmissive 2.47, GI 1.92, Reflection Trace 1.58 |
| classroom2 | 0.291 | 0.453 | +0.002 | 12.84 | 12.37 | Reflection Trace 3.43, GI 1.74, Main Visibility 1.14 |
| glass-of-water | 0.285 | 0.414 | +0.029 | 14.08 | 20.83 | Main Transmissive 11.74, Reflection Trace 3.55, Main Visibility 0.59 |
| coffee-maker | 0.267 | 0.299 | +0.078 | 8.72 | 9.54 | Main Transmissive 2.18, Reflection Trace 1.19, Main Visibility 1.05 |
| kitchen | 0.257 | 0.321 | -0.112 | 9.50 | 8.35 | Reflection Trace 1.37, Main Visibility Classify 0.97, Main Visibility 0.75 |
| living-room | 0.253 | 0.315 | -0.060 | 8.23 | 8.50 | Reflection Trace 1.56, Main Visibility 1.10, GI 0.96 |
| bmw-m6 | 0.250 | 0.294 | -0.133 | 5.90 | 10.90 | Reflection Trace 2.31, Main Transmissive 2.31, Main Visibility 1.34 |
| living-room-2 | 0.215 | 0.257 | -0.141 | 8.79 | 8.81 | Reflection Trace 2.04, GI 1.02, Main Visibility Classify 0.95 |
| modern-hall | 0.210 | 0.240 | -0.137 | 8.67 | 6.47 | Main Visibility Classify 0.95, Main Visibility 0.80, Reflection Trace 0.73 |
| classroom | 0.208 | 0.275 | +0.148 | 9.66 | 6.52 | Reflection Trace 1.26, Main Visibility Classify 0.94, Main Visibility 0.57 |
| teapot-full | 0.207 | 0.253 | +0.019 | 10.04 | 10.42 | Main Transmissive 6.33, Main Visibility 0.80, Shadow Classify 0.76 |
| staircase | 0.194 | 0.255 | -0.002 | 6.16 | 8.37 | Reflection Trace 1.64, GI 1.27, Main Visibility Classify 0.95 |
| bathroom | 0.179 | 0.295 | +0.009 | 9.08 | 9.38 | Reflection Trace 2.15, GI 1.21, Main Visibility Classify 0.95 |
| vintage-car | 0.144 | 0.192 | -0.124 | 4.68 | 8.95 | Main Transmissive 2.35, Main Visibility Classify 0.95, Main Visibility 0.85 |
| veach-mis | 0.137 | 0.159 | +0.009 | 3.69 | 5.01 | Reflection Trace 0.96, Main Visibility 0.68, GI 0.41 |
| bathroom2 | 0.137 | 0.170 | -0.034 | 7.09 | 7.63 | Reflection Trace 1.25, Main Visibility Classify 0.95, Main Visibility 0.78 |
| pontiac-gto | 0.130 | 0.179 | -0.065 | 4.44 | 6.16 | Main Transmissive 1.30, Main Visibility Classify 0.95, Main Visibility 0.52 |
| spaceship | 0.128 | 0.177 | -0.036 | 2.80 | 9.06 | Main Transmissive 1.93, Reflection Trace 1.16, Main Visibility Classify 0.95 |
| veach-ajar | 0.121 | 0.138 | -0.080 | 6.47 | 4.82 | Main Transmissive 0.68, Main Visibility 0.67, Composite 0.46 |
| veach-bidir | 0.084 | 0.107 | -0.007 | 2.99 | 4.37 | GI 0.61, Main Visibility 0.43, Upscale Accumulate 0.31 |
| house | 0.076 | 0.141 | -0.015 | 4.97 | 4.47 | Main Transmissive 0.87, Composite 0.42, Prepass 0.41 |
| dragon | 0.076 | 0.220 | +0.013 | 1.45 | 3.05 | GI 0.76, Upscale Accumulate 0.31, Composite 0.28 |
| lamp | 0.066 | 0.108 | -0.017 | 2.83 | 7.18 | Main Visibility 0.94, Main Visibility Classify 0.92, Reflection Trace 0.64 |
| teapot | 0.063 | 0.069 | -0.047 | 4.03 | 5.28 | Main Visibility Classify 0.95, Shadow Classify 0.75, Main Visibility 0.63 |
| material-testball | 0.063 | 0.074 | -0.039 | 3.07 | 5.37 | Main Visibility Classify 0.95, Shadow Classify 0.79, Main Visibility 0.64 |
| cornell-box | 0.056 | 0.063 | -0.029 | 1.12 | 3.59 | GI 0.88, Main Visibility 0.43, Upscale Accumulate 0.31 |
