# Research scenes: measures

speedo against the glTF research set's path traced references on every platform, written by scripts/researchchart.ps1 with the chart beside it (overview.jpg) from each platform's captures and measures:

- **macOS Metal** ([its measures](captures/macos-metal/measures.md)): Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-10, commit 64541cc7b.
- **Windows Vulkan** ([its measures](captures/windows-vulkan/measures.md)): Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-12, commit 48bb3913.

- **Blurred**: the mean |log2| difference of the capture's and the reference's linear luminances blurred over 8 pixels, in stops (1 is twice or half the light): the lighting's error rather than its noise. The scenes are ordered by its mean over the platforms, the most unlike first.
- **Light**: log2 of the capture's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Frame**: the client's median frame time after the lighting settled, at the size each platform's measures name with balanced upscaling, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission), run at researchcompare.ps1's glass set (each platform's measures name it).

| Scene | Glass | macOS Metal blurred | light | frame | Windows Vulkan blurred | light | frame |
|---|---|---:|---:|---:|---:|---:|---:|
| classroom2 | yes | 0.478 | -0.076 | 73.45 | 0.479 | -0.073 | 12.50 |
| cornell-caustic | yes | 0.474 | +0.074 | 38.86 | 0.474 | +0.074 | 7.53 |
| crown | yes | 0.293 | -0.199 | 83.56 | 0.320 | -0.243 | 14.13 |
| kitchen | yes | 0.275 | -0.115 | 51.35 | 0.269 | -0.107 | 9.84 |
| living-room | yes | 0.253 | -0.060 | 60.59 | 0.256 | -0.058 | 9.68 |
| veach-ajar | yes | 0.251 | -0.181 | 37.23 | 0.249 | -0.180 | 6.99 |
| bmw-m6 | yes | 0.254 | -0.086 | 74.59 | 0.245 | -0.087 | 10.85 |
| coffee-maker | yes | 0.241 | +0.098 | 55.08 | 0.240 | +0.098 | 11.10 |
| modern-hall | yes | 0.233 | -0.149 | 37.71 | 0.236 | -0.150 | 8.38 |
| living-room-2 | yes | 0.227 | -0.133 | 57.10 | 0.226 | -0.131 | 9.82 |
| staircase | yes | 0.222 | -0.017 | 52.41 | 0.222 | -0.016 | 9.67 |
| classroom |  | 0.216 | +0.141 | 45.82 | 0.212 | +0.130 | 7.78 |
| teapot-full | yes | 0.203 | +0.032 | 69.54 | 0.203 | +0.029 | 13.29 |
| bathroom2 | yes | 0.178 | -0.063 | 47.02 | 0.183 | -0.069 | 9.09 |
| glass-of-water | yes | 0.178 | +0.005 | 171.85 | 0.170 | +0.016 | 20.24 |
| bathroom | yes | 0.181 | -0.005 | 54.82 | 0.165 | -0.017 | 10.19 |
| veach-bidir | yes | 0.157 | -0.070 | 29.73 | 0.166 | -0.075 | 5.50 |
| veach-mis |  | 0.143 | +0.009 | 33.44 | 0.144 | +0.011 | 6.53 |
| breakfast-room |  | 0.127 | -0.018 | 40.76 | 0.130 | -0.020 | 7.82 |
| spaceship | yes | 0.107 | -0.059 | 54.19 | 0.115 | -0.056 | 10.72 |
| cornell-box |  | 0.096 | -0.065 | 23.09 | 0.103 | -0.073 | 4.74 |
| pontiac-gto | yes | 0.090 | -0.069 | 33.37 | 0.099 | -0.068 | 7.62 |
| vintage-car | yes | 0.090 | -0.047 | 62.15 | 0.095 | -0.053 | 10.59 |
| dragon |  | 0.091 | +0.011 | 17.52 | 0.091 | +0.011 | 3.57 |
| house | yes | 0.070 | +0.027 | 26.28 | 0.070 | +0.027 | 5.36 |
| lamp | yes | 0.055 | -0.033 | 40.80 | 0.054 | -0.032 | 9.33 |
| teapot |  | 0.041 | -0.030 | 34.14 | 0.045 | -0.035 | 7.42 |
| material-testball |  | 0.035 | -0.020 | 35.67 | 0.041 | -0.024 | 7.55 |
