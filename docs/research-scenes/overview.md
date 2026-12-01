# Research scenes: measures

speedo (extended) against the glTF research set's path traced references, written by scripts/researchcompare.ps1 with the chart beside it (overview.jpg). Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-01, commit 6b61c97c.

- **Blurred** and **sharp**: the mean |log2| difference of the two images' linear luminances, in stops (1 is twice or half the light), blurred over 8 pixels (the lighting's error rather than its noise) and per pixel. The scenes are ordered by the blurred one, the most unlike first.
- **Light**: log2 of speedo's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Mean**: the mean channel difference, in levels of 255.
- **Frame**: the client's median frame time at 2560x1440 with balanced upscaling after the lighting settled, and the costliest passes' gpu times, in ms.

| Scene | Blurred | Sharp | Light | Mean | Frame | Costliest passes |
|---|---:|---:|---:|---:|---:|---|
| cornell-caustic | 0.481 | 0.484 | +0.072 | 15.08 | 7.70 | Main Transmissive 3.62, GI 0.66, Main Visibility 0.44 |
| glass-of-water | 0.413 | 0.550 | -0.048 | 16.56 | 19.45 | Main Transmissive 11.21, Reflection Trace 2.70, Main Visibility 0.59 |
| breakfast-room | 0.304 | 0.511 | -0.056 | 7.86 | 5.99 | Main Visibility Classify 0.91, GI 0.72, Main Visibility 0.60 |
| crown | 0.300 | 0.466 | -0.216 | 13.11 | 11.85 | Main Transmissive 2.45, GI 1.91, Reflection Trace 1.54 |
| classroom2 | 0.291 | 0.453 | +0.002 | 12.84 | 12.02 | Reflection Trace 3.06, GI 1.75, Composite 1.37 |
| coffee-maker | 0.272 | 0.311 | +0.067 | 8.87 | 9.47 | Main Transmissive 2.16, Reflection Trace 1.14, Main Visibility 1.05 |
| kitchen | 0.257 | 0.321 | -0.114 | 9.52 | 8.34 | Reflection Trace 1.38, Main Visibility Classify 0.95, Main Visibility 0.76 |
| living-room | 0.252 | 0.315 | -0.058 | 8.24 | 8.41 | Reflection Trace 1.49, Main Visibility 1.09, GI 0.95 |
| bmw-m6 | 0.250 | 0.294 | -0.132 | 5.90 | 10.69 | Main Transmissive 2.30, Reflection Trace 2.08, Main Visibility 1.93 |
| living-room-2 | 0.212 | 0.254 | -0.138 | 8.69 | 8.76 | Reflection Trace 1.98, GI 1.01, Main Visibility Classify 0.95 |
| modern-hall | 0.210 | 0.239 | -0.137 | 8.66 | 6.46 | Main Visibility Classify 0.95, Main Visibility 0.80, Reflection Trace 0.69 |
| classroom | 0.208 | 0.275 | +0.147 | 9.67 | 6.42 | Reflection Trace 1.16, Main Visibility Classify 0.94, Main Visibility 0.57 |
| teapot-full | 0.207 | 0.253 | +0.019 | 10.05 | 10.33 | Main Transmissive 6.21, Main Visibility 0.80, Shadow Classify 0.76 |
| staircase | 0.193 | 0.254 | -0.002 | 6.16 | 8.33 | Reflection Trace 1.58, GI 1.26, Main Visibility Classify 0.95 |
| bathroom | 0.179 | 0.295 | +0.009 | 9.09 | 9.31 | Reflection Trace 2.11, GI 1.21, Main Visibility Classify 0.95 |
| vintage-car | 0.144 | 0.192 | -0.124 | 4.68 | 8.86 | Main Transmissive 2.33, Main Visibility Classify 0.95, Main Visibility 0.84 |
| bathroom2 | 0.137 | 0.170 | -0.034 | 7.09 | 7.61 | Reflection Trace 1.22, Main Visibility Classify 0.95, Composite 0.65 |
| veach-mis | 0.136 | 0.158 | +0.009 | 3.68 | 4.92 | Reflection Trace 0.86, Main Visibility 0.68, GI 0.42 |
| pontiac-gto | 0.130 | 0.179 | -0.065 | 4.44 | 6.20 | Main Transmissive 1.27, Main Visibility Classify 0.99, Main Visibility 0.52 |
| spaceship | 0.130 | 0.178 | -0.038 | 2.82 | 9.11 | Main Transmissive 1.88, Reflection Trace 1.25, Main Visibility Classify 0.95 |
| veach-ajar | 0.121 | 0.138 | -0.080 | 6.48 | 4.84 | Main Visibility 0.86, Main Transmissive 0.68, Composite 0.59 |
| veach-bidir | 0.084 | 0.107 | -0.007 | 2.99 | 4.38 | GI 0.60, Main Visibility 0.43, Upscale Accumulate 0.31 |
| house | 0.076 | 0.141 | -0.015 | 4.97 | 4.49 | Main Transmissive 0.88, Prepass 0.41, Composite 0.40 |
| dragon | 0.076 | 0.221 | +0.013 | 1.46 | 3.07 | GI 0.77, Upscale Accumulate 0.31, Composite 0.28 |
| lamp | 0.066 | 0.108 | -0.018 | 2.85 | 7.20 | Main Visibility 0.93, Main Visibility Classify 0.92, Reflection Trace 0.64 |
| teapot | 0.063 | 0.068 | -0.047 | 4.02 | 5.32 | Main Visibility Classify 0.95, Shadow Classify 0.75, Main Visibility 0.62 |
| material-testball | 0.063 | 0.074 | -0.039 | 3.07 | 5.40 | Main Visibility Classify 0.95, Shadow Classify 0.79, Main Visibility 0.64 |
| cornell-box | 0.056 | 0.063 | -0.029 | 1.12 | 3.63 | GI 0.88, Main Visibility 0.43, Upscale Accumulate 0.31 |
