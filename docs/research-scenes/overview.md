# Research scenes: measures

speedo against the glTF research set's path traced references on every platform, written by scripts/researchchart.ps1 with the chart beside it (overview.jpg) from each platform's captures and measures:

- **macOS Metal** ([its measures](captures/macos-metal/measures.md)): Captured and timed on macOS 27.2.1, Metal, Apple M4 Pro, hardware ray tracing; 2026-12-08, commit cbbc50af7.
- **Windows Vulkan** ([its measures](captures/windows-vulkan/measures.md)): Captured and timed on Windows 10.0.26300.0, Vulkan, NVIDIA GeForce RTX 4070 Ti SUPER, hardware ray tracing; 2026-12-05, commit 945ef2d5.

- **Blurred**: the mean |log2| difference of the capture's and the reference's linear luminances blurred over 8 pixels, in stops (1 is twice or half the light): the lighting's error rather than its noise. The scenes are ordered by its mean over the platforms, the most unlike first.
- **Light**: log2 of the capture's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.
- **Frame**: the client's median frame time after the lighting settled, at the size each platform's measures name with balanced upscaling, in ms.
- **Glass**: the scenes with glass (a material with KHR_materials_transmission), run at researchcompare.ps1's glass set (each platform's measures name it).

| Scene | Glass | macOS Metal blurred | light | frame | Windows Vulkan blurred | light | frame |
|---|---|---:|---:|---:|---:|---:|---:|
| cornell-caustic | yes | 0.475 | +0.074 | 39.14 | 0.473 | +0.075 | 8.26 |
| classroom2 | yes | 0.493 | -0.091 | 72.16 | 0.430 | -0.079 | 14.41 |
| crown | yes | 0.288 | -0.192 | 82.48 | 0.281 | -0.189 | 16.59 |
| bmw-m6 | yes | 0.280 | -0.104 | 71.86 | 0.256 | -0.136 | 13.48 |
| living-room | yes | 0.260 | -0.078 | 59.79 | 0.240 | -0.062 | 9.68 |
| coffee-maker | yes | 0.245 | +0.101 | 54.28 | 0.238 | +0.102 | 13.89 |
| breakfast-room |  | 0.150 | -0.025 | 38.02 | 0.304 | -0.056 | 6.19 |
| kitchen | yes | 0.248 | -0.110 | 50.60 | 0.199 | -0.080 | 9.63 |
| classroom |  | 0.216 | +0.172 | 44.15 | 0.200 | +0.135 | 6.81 |
| teapot-full | yes | 0.207 | +0.013 | 68.91 | 0.207 | +0.015 | 17.38 |
| staircase | yes | 0.208 | -0.013 | 51.87 | 0.188 | +0.000 | 9.39 |
| modern-hall | yes | 0.205 | -0.133 | 37.26 | 0.174 | -0.111 | 7.04 |
| living-room-2 | yes | 0.208 | -0.132 | 55.88 | 0.169 | -0.102 | 9.71 |
| bathroom | yes | 0.181 | +0.002 | 54.25 | 0.175 | +0.015 | 10.81 |
| glass-of-water | yes | 0.177 | +0.006 | 171.01 | 0.177 | +0.006 | 61.61 |
| veach-ajar | yes | 0.193 | -0.139 | 36.61 | 0.141 | -0.099 | 5.80 |
| veach-mis |  | 0.149 | +0.009 | 32.51 | 0.139 | +0.007 | 5.20 |
| pontiac-gto | yes | 0.174 | -0.118 | 33.25 | 0.113 | -0.077 | 8.26 |
| bathroom2 | yes | 0.152 | -0.047 | 46.55 | 0.134 | -0.030 | 8.14 |
| vintage-car | yes | 0.117 | -0.079 | 59.35 | 0.141 | -0.118 | 13.18 |
| spaceship | yes | 0.145 | -0.076 | 53.66 | 0.109 | -0.060 | 12.36 |
| veach-bidir | yes | 0.132 | -0.061 | 29.28 | 0.077 | -0.020 | 4.60 |
| dragon |  | 0.094 | +0.004 | 16.82 | 0.076 | +0.013 | 3.11 |
| cornell-box |  | 0.085 | -0.056 | 22.88 | 0.058 | -0.030 | 3.68 |
| house | yes | 0.058 | +0.003 | 25.07 | 0.077 | -0.015 | 4.63 |
| teapot |  | 0.057 | -0.045 | 31.12 | 0.063 | -0.047 | 5.44 |
| material-testball |  | 0.052 | -0.035 | 32.50 | 0.063 | -0.039 | 5.51 |
| lamp | yes | 0.054 | -0.031 | 40.06 | 0.059 | -0.020 | 8.09 |
