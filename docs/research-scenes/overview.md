# Research scenes: measures

speedo against the glTF research set's path traced references on every platform, written by scripts/researchchart.ps1 with the chart beside it (overview.jpg) from each platform's captures and measures:

- **macOS Metal** ([its measures](captures/macos-metal/measures.md)): Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-11-27, commit 6476eef7.
- **Windows Vulkan** ([its measures](captures/windows-vulkan/measures.md)): Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-05, commit 945ef2d5.

- **Blurred**: the mean |log2| difference of the capture's and the reference's linear luminances blurred over 8 pixels, in stops (1 is twice or half the light): the lighting's error rather than its noise. The scenes are ordered by its mean over the platforms, the most unlike first.
- **Light**: log2 of the capture's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Frame**: the client's median frame time after the lighting settled, at the size each platform's measures name with balanced upscaling, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission), run at researchcompare.ps1's glass set (each platform's measures name it).

| Scene | Glass | macOS Metal blurred | light | frame | Windows Vulkan blurred | light | frame |
|---|---|---:|---:|---:|---:|---:|---:|
| classroom2 | yes | 0.657 | -0.187 | 54.59 | 0.430 | -0.079 | 14.41 |
| cornell-caustic | yes | 0.474 | +0.073 | 38.89 | 0.473 | +0.075 | 8.26 |
| glass-of-water | yes | 0.738 | -0.242 | 105.59 | 0.177 | +0.006 | 61.61 |
| crown | yes | 0.487 | -0.446 | 61.03 | 0.281 | -0.189 | 16.59 |
| bmw-m6 | yes | 0.388 | -0.214 | 62.28 | 0.256 | -0.136 | 13.48 |
| breakfast-room |  | 0.314 | -0.039 | 24.40 | 0.304 | -0.056 | 6.19 |
| coffee-maker | yes | 0.352 | +0.059 | 47.01 | 0.238 | +0.102 | 13.89 |
| living-room | yes | 0.293 | -0.033 | 45.40 | 0.240 | -0.062 | 9.68 |
| classroom |  | 0.291 | -0.056 | 39.27 | 0.200 | +0.135 | 6.81 |
| kitchen | yes | 0.267 | -0.072 | 34.83 | 0.199 | -0.080 | 9.63 |
| bathroom | yes | 0.263 | -0.072 | 37.74 | 0.175 | +0.015 | 10.81 |
| teapot-full | yes | 0.206 | +0.026 | 52.61 | 0.207 | +0.015 | 17.38 |
| modern-hall | yes | 0.209 | -0.135 | 24.20 | 0.174 | -0.111 | 7.04 |
| veach-mis |  | 0.243 | -0.087 | 21.14 | 0.139 | +0.007 | 5.20 |
| staircase | yes | 0.174 | -0.009 | 38.12 | 0.188 | +0.000 | 9.39 |
| bathroom2 | yes | 0.190 | -0.075 | 34.30 | 0.134 | -0.030 | 8.14 |
| vintage-car | yes | 0.170 | -0.147 | 64.40 | 0.141 | -0.118 | 13.18 |
| living-room-2 | yes | 0.124 | -0.065 | 39.95 | 0.169 | -0.102 | 9.71 |
| pontiac-gto | yes | 0.179 | -0.098 | 26.57 | 0.113 | -0.077 | 8.26 |
| spaceship | yes | 0.180 | -0.196 | 39.03 | 0.109 | -0.060 | 12.36 |
| dragon |  | 0.202 | +0.070 | 14.39 | 0.076 | +0.013 | 3.11 |
| veach-ajar | yes | 0.107 | -0.014 | 26.44 | 0.141 | -0.099 | 5.80 |
| lamp | yes | 0.186 | +0.047 | 26.78 | 0.059 | -0.020 | 8.09 |
| veach-bidir | yes | 0.157 | -0.065 | 22.87 | 0.077 | -0.020 | 4.60 |
| house | yes | 0.094 | +0.002 | 17.13 | 0.077 | -0.015 | 4.63 |
| teapot |  | 0.079 | -0.050 | 18.75 | 0.063 | -0.047 | 5.44 |
| material-testball |  | 0.070 | -0.039 | 18.25 | 0.063 | -0.039 | 5.51 |
| cornell-box |  | 0.057 | -0.008 | 16.85 | 0.058 | -0.030 | 3.68 |
