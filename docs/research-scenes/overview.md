# Research scenes: measures

speedo against the glTF research set's path traced references on every platform, written by scripts/researchchart.ps1 with the chart beside it (overview.jpg) from each platform's captures and measures:

- **macOS Metal** ([its measures](captures/macos-metal/measures.md)): Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-23, commit a5fb5d99e.
- **Windows Vulkan** ([its measures](captures/windows-vulkan/measures.md)): Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-12, commit 48bb3913.

- **Blurred**: the mean |log2| difference of the capture's and the reference's linear luminances blurred over 8 pixels, in stops (1 is twice or half the light): the lighting's error rather than its noise. The scenes are ordered by its mean over the platforms, the most unlike first.
- **Light**: log2 of the capture's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Frame**: the client's median frame time after the lighting settled, at the size each platform's measures name with balanced upscaling, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission), run at researchcompare.ps1's glass set (each platform's measures name it).

| Scene | Glass | macOS Metal blurred | light | frame | Windows Vulkan blurred | light | frame |
|---|---|---:|---:|---:|---:|---:|---:|
| classroom2 | yes | 0.474 | -0.072 | 57.04 | 0.479 | -0.073 | 12.50 |
| cornell-caustic | yes | 0.474 | +0.074 | 41.80 | 0.474 | +0.074 | 7.53 |
| crown | yes | 0.318 | -0.242 | 73.76 | 0.320 | -0.243 | 14.13 |
| kitchen | yes | 0.275 | -0.111 | 43.53 | 0.269 | -0.107 | 9.84 |
| living-room | yes | 0.253 | -0.059 | 48.96 | 0.256 | -0.058 | 9.68 |
| bmw-m6 | yes | 0.258 | -0.089 | 59.35 | 0.245 | -0.087 | 10.85 |
| veach-ajar | yes | 0.252 | -0.182 | 35.27 | 0.249 | -0.180 | 6.99 |
| coffee-maker | yes | 0.240 | +0.100 | 51.52 | 0.240 | +0.098 | 11.10 |
| modern-hall | yes | 0.238 | -0.151 | 34.33 | 0.236 | -0.150 | 8.38 |
| living-room-2 | yes | 0.227 | -0.133 | 45.65 | 0.226 | -0.131 | 9.82 |
| staircase | yes | 0.222 | -0.015 | 43.21 | 0.222 | -0.016 | 9.67 |
| classroom |  | 0.229 | +0.159 | 36.79 | 0.212 | +0.130 | 7.78 |
| teapot-full | yes | 0.203 | +0.032 | 68.77 | 0.203 | +0.029 | 13.29 |
| bathroom2 | yes | 0.181 | -0.068 | 39.85 | 0.183 | -0.069 | 9.09 |
| glass-of-water | yes | 0.169 | +0.016 | 134.11 | 0.170 | +0.016 | 20.24 |
| bathroom | yes | 0.169 | -0.018 | 44.29 | 0.165 | -0.017 | 10.19 |
| veach-bidir | yes | 0.158 | -0.070 | 28.73 | 0.166 | -0.075 | 5.50 |
| veach-mis |  | 0.143 | +0.010 | 28.25 | 0.144 | +0.011 | 6.53 |
| breakfast-room |  | 0.126 | -0.017 | 36.72 | 0.130 | -0.020 | 7.82 |
| spaceship | yes | 0.108 | -0.054 | 48.13 | 0.115 | -0.056 | 10.72 |
| cornell-box |  | 0.096 | -0.065 | 22.24 | 0.103 | -0.073 | 4.74 |
| pontiac-gto | yes | 0.091 | -0.060 | 30.26 | 0.099 | -0.068 | 7.62 |
| vintage-car | yes | 0.091 | -0.048 | 57.73 | 0.095 | -0.053 | 10.59 |
| dragon |  | 0.091 | +0.011 | 16.84 | 0.091 | +0.011 | 3.57 |
| house | yes | 0.069 | +0.027 | 24.67 | 0.070 | +0.027 | 5.36 |
| lamp | yes | 0.055 | -0.033 | 37.05 | 0.054 | -0.032 | 9.33 |
| teapot |  | 0.041 | -0.031 | 32.10 | 0.045 | -0.035 | 7.42 |
| material-testball |  | 0.038 | -0.020 | 33.40 | 0.041 | -0.024 | 7.55 |
