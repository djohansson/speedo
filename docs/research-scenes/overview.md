# Research scenes: measures

speedo against the glTF research set's path traced references on every platform, written by scripts/researchchart.ps1 with the chart beside it (overview.jpg) from each platform's captures and measures:

- **macOS Metal** ([its measures](captures/macos-metal/measures.md)): Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-10, commit 64541cc7b.
- **Windows Vulkan** ([its measures](captures/windows-vulkan/measures.md)): Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-05, commit 945ef2d5.

- **Blurred**: the mean |log2| difference of the capture's and the reference's linear luminances blurred over 8 pixels, in stops (1 is twice or half the light): the lighting's error rather than its noise. The scenes are ordered by its mean over the platforms, the most unlike first.
- **Light**: log2 of the capture's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Frame**: the client's median frame time after the lighting settled, at the size each platform's measures name with balanced upscaling, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission), run at researchcompare.ps1's glass set (each platform's measures name it).

| Scene | Glass | macOS Metal blurred | light | frame | Windows Vulkan blurred | light | frame |
|---|---|---:|---:|---:|---:|---:|---:|
| cornell-caustic | yes | 0.474 | +0.074 | 38.86 | 0.473 | +0.075 | 8.26 |
| classroom2 | yes | 0.478 | -0.076 | 73.45 | 0.430 | -0.079 | 14.41 |
| crown | yes | 0.293 | -0.199 | 83.56 | 0.281 | -0.189 | 16.59 |
| bmw-m6 | yes | 0.254 | -0.086 | 74.59 | 0.256 | -0.136 | 13.48 |
| living-room | yes | 0.253 | -0.060 | 60.59 | 0.240 | -0.062 | 9.68 |
| coffee-maker | yes | 0.241 | +0.098 | 55.08 | 0.238 | +0.102 | 13.89 |
| kitchen | yes | 0.275 | -0.115 | 51.35 | 0.199 | -0.080 | 9.63 |
| breakfast-room |  | 0.127 | -0.018 | 40.76 | 0.304 | -0.056 | 6.19 |
| classroom |  | 0.216 | +0.141 | 45.82 | 0.200 | +0.135 | 6.81 |
| teapot-full | yes | 0.203 | +0.032 | 69.54 | 0.207 | +0.015 | 17.38 |
| staircase | yes | 0.222 | -0.017 | 52.41 | 0.188 | +0.000 | 9.39 |
| modern-hall | yes | 0.233 | -0.149 | 37.71 | 0.174 | -0.111 | 7.04 |
| living-room-2 | yes | 0.227 | -0.133 | 57.10 | 0.169 | -0.102 | 9.71 |
| veach-ajar | yes | 0.251 | -0.181 | 37.23 | 0.141 | -0.099 | 5.80 |
| bathroom | yes | 0.181 | -0.005 | 54.82 | 0.175 | +0.015 | 10.81 |
| glass-of-water | yes | 0.178 | +0.005 | 171.85 | 0.177 | +0.006 | 61.61 |
| bathroom2 | yes | 0.178 | -0.063 | 47.02 | 0.134 | -0.030 | 8.14 |
| veach-mis |  | 0.143 | +0.009 | 33.44 | 0.139 | +0.007 | 5.20 |
| veach-bidir | yes | 0.157 | -0.070 | 29.73 | 0.077 | -0.020 | 4.60 |
| vintage-car | yes | 0.090 | -0.047 | 62.15 | 0.141 | -0.118 | 13.18 |
| spaceship | yes | 0.107 | -0.059 | 54.19 | 0.109 | -0.060 | 12.36 |
| pontiac-gto | yes | 0.090 | -0.069 | 33.37 | 0.113 | -0.077 | 8.26 |
| dragon |  | 0.091 | +0.011 | 17.52 | 0.076 | +0.013 | 3.11 |
| cornell-box |  | 0.096 | -0.065 | 23.09 | 0.058 | -0.030 | 3.68 |
| house | yes | 0.070 | +0.027 | 26.28 | 0.077 | -0.015 | 4.63 |
| lamp | yes | 0.055 | -0.033 | 40.80 | 0.059 | -0.020 | 8.09 |
| teapot |  | 0.041 | -0.030 | 34.14 | 0.063 | -0.047 | 5.44 |
| material-testball |  | 0.035 | -0.020 | 35.67 | 0.063 | -0.039 | 5.51 |
