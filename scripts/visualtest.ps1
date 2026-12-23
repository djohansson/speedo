<#
.SYNOPSIS
The client's frames checked against its own references (docs/visual-testing-plan.md, step 3).

.DESCRIPTION
Each check renders one scene twice, headless and repeatable (SPEEDO_REPEATABLE=1, with the exposure, the date and the
time pinned), as two views to compare: a debug view and its reference, or one setting and another. The first is the
reference, the second the capture, and build/<preset>/imagecompare measures the capture against the reference and fails
it past the check's thresholds. A check fails too where a client does (its log is kept). The captures and the
differences image are kept under <work>/<check>. Prints each check's result and how long it took: no time budget is set
yet, it is measured first (the user's call, 2026-11-11).

A consecutive check renders once and saves its last frames (Consecutive: their count, SPEEDO_CAPTURE_COUNT), each
compared against the next, the check failing on any pair: what should hold still from frame to frame.

The research checks render once: a scene of the glTF research set in its own conditions, against its path tracer's
reference image, scaled to the capture's size (imagecompare --fit, kept as reference.bmp): what the renderer
approximates, held where it is (docs/research-scenes-plan.md, step 10).

The thresholds leave a few times what was measured when each check was made (in its comment), so that they fail on a
real change and not on a run's noise: a check whose measures move should be looked at, not loosened.

-Validate loads the validation layer into the clients, as assettest.ps1 -Validate does (its settings, each client's
messages in a file of its own appended to its log), and a check fails on a client's validation messages, load failures
or sanitizer reports, as assettest's client runs do: CI's checks of the client itself.

-Jobs <n> runs n clients at once (by default as many as the machine's cores, memory and gpu memory take, as assettest.ps1's:
Get-ClientJobs in gpu.ps1; one at a time where the clients take ray queries on macOS), a check's two runs side by side
too, each worker with a user profile dir of its own under <work> (user-1 to user-n, made from <work>/user, which a first
run alone warms where there is none); one at a time, <work>/user alone. The results print in the checks' order.

-Only <names> runs those checks alone, -Skip <names> every check but those. A Vulkan client
(SPEEDO_GRAPHICS_API=vulkan) needs a driver: on macOS the mesa port's KosmicKrisp unless VK_DRIVER_FILES is set (lavapipe's, say, beside it: install/arm64-osx-release/share/vulkan/icd.d/lvp_icd.aarch64.json);
the Metal and D3D12 clients take none. The ray query check needs a driver with ray queries other than KosmicKrisp
(two clients tracing, one after the other, which is more than the rule there allows without asking): lavapipe's. On
Metal it runs only where SPEEDO_RAY_QUERY=1 asks for it, as the client takes ray queries on macOS: Metal's ray tracing
restarts the gpu now and then on macOS 27 (docs/notes/indirect-lighting.md).

.EXAMPLE
pwsh scripts/visualtest.ps1 -Preset arm64-osx-clang-profile -Work /tmp/visual
#>
[CmdletBinding()]
param(
	[Parameter(Mandatory = $true)] [string] $Preset,
	[string] $Work,
	[string[]] $Only, # not -Check: PowerShell's names are case-insensitive, and the loop's $check would overwrite it
	[string[]] $Skip,
	[string] $Size = '640x360',
	[int] $TimeoutSeconds = 600,
	[int] $Jobs = 0, # 0: from the machine's resources (see gpu.ps1's Get-ClientJobs)
	[switch] $Validate
)
# the clients don't record Tracy's events (SPEEDO_TRACY=0, see core/profiling.h): a profile build's grew their memory
# by about 65 MB a second, kept for a profiler that never connects
if (-not $env:SPEEDO_TRACY) { $env:SPEEDO_TRACY = '0' }
$ErrorActionPreference = 'Stop'
# the gpu's lock and stopping a client past its time (Enter-GpuLock, Stop-Client: see gpu.ps1)
. (Join-Path $PSScriptRoot 'gpu.ps1')
# -Only a,b (and -Skip) from a shell (pwsh -File) comes as one string
$Only = @($Only | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$Skip = @($Skip | ForEach-Object { $_ -split ',' } | Where-Object { $_ })

$root = Split-Path -Parent $PSScriptRoot
$exe = if ($IsWindows) { '.exe' } else { '' }
$build = Join-Path $root "build/$Preset"
$clientExe = Join-Path $build "client$exe"
$compareExe = Join-Path $build "imagecompare$exe"
foreach ($tool in $clientExe, $compareExe)
{
	if (-not (Test-Path -LiteralPath $tool -PathType Leaf))
	{
		[Console]::Error.WriteLine("no ${tool}: build preset '$Preset' first")
		exit 2
	}
}
if (-not $Work)
{
	$Work = Join-Path ([IO.Path]::GetTempPath()) "speedo-visualtest-$PID"
}
New-Item -ItemType Directory -Force -Path $Work | Out-Null
$Work = (Resolve-Path -LiteralPath $Work).Path
# the clients' profiles share one shader cache, the checkout's default profile's (SPEEDO_SHADER_CACHE: each profile's own
# otherwise, see gfx::ShaderLoader), so that a shader is compiled once, whichever script, worker or client run by hand
# meets it first
if (-not $env:SPEEDO_SHADER_CACHE) { $env:SPEEDO_SHADER_CACHE = Join-Path $root '.speedo/shader-cache' }

# the install tree's libraries, as assettest.ps1 finds them
$config = $Preset.Substring($Preset.LastIndexOf('-') + 1)
$triplet = $Preset.Substring(0, $Preset.LastIndexOf('-'))
$lib = Join-Path $root ("install/$triplet/" + $(if ($config -eq 'debug') { 'debug/' } else { '' }) + $(if ($IsWindows) { 'bin' } else { 'lib' }))
$separator = [IO.Path]::PathSeparator
if ($IsMacOS)
{
	$env:DYLD_LIBRARY_PATH = if ($env:DYLD_LIBRARY_PATH) { "$lib$separator$env:DYLD_LIBRARY_PATH" } else { $lib }
}
elseif ($IsLinux)
{
	$env:LD_LIBRARY_PATH = if ($env:LD_LIBRARY_PATH) { "$lib$separator$env:LD_LIBRARY_PATH" } else { $lib }
}
else
{
	$env:PATH = "$lib$separator$env:PATH"
}
# -Validate: the validation layer through the environment, with assettest.ps1's settings (a debug client loads it itself);
# on Windows its manifest is beside its dll, elsewhere in share/vulkan/explicit_layer.d
$validating = $Validate -and $config -ne 'debug'
if ($Validate)
{
	if (-not $env:VK_LAYER_PATH)
	{
		$env:VK_LAYER_PATH = if ($IsWindows) { $lib } else { Join-Path $root "install/$triplet/share/vulkan/explicit_layer.d" }
	}
}
if ($validating)
{
	$layer = 'VK_LAYER_KHRONOS_validation'
	$env:VK_INSTANCE_LAYERS = if ($env:VK_INSTANCE_LAYERS) { "$layer$separator$env:VK_INSTANCE_LAYERS" } else { $layer }
	$settings = [ordered]@{
		VALIDATE_CORE = 'true'
		VALIDATE_SYNC = if ($env:SPEEDO_VALIDATE_SYNC) { 'true' } else { 'false' }
		THREAD_SAFETY = 'true'
		DEBUG_ACTION = 'VK_DBG_LAYER_ACTION_LOG_MSG'
		REPORT_FLAGS = 'info,warn,perf,error'
		ENABLE_MESSAGE_LIMIT = 'true'
		DUPLICATE_MESSAGE_LIMIT = '3'
		MESSAGE_ID_FILTER = 'WARNING-CreateInstance-debug-warning'
	}
	foreach ($name in $settings.Keys)
	{
		if (-not [Environment]::GetEnvironmentVariable("VK_KHRONOS_VALIDATION_$name"))
		{
			[Environment]::SetEnvironmentVariable("VK_KHRONOS_VALIDATION_$name", $settings[$name])
		}
	}
}
# the clients' graphics api: SPEEDO_GRAPHICS_API's, or the client's default where it's unset (metal on macOS, vulkan
# elsewhere, see client/capi.cpp), set for them, so that what's validated below is theirs
if (-not $env:SPEEDO_GRAPHICS_API)
{
	$env:SPEEDO_GRAPHICS_API = if ($IsMacOS) { 'metal' } else { 'vulkan' }
}
Write-Host "graphics api: $env:SPEEDO_GRAPHICS_API"
# -Validate with the clients on Metal (SPEEDO_GRAPHICS_API=metal): Metal's api validation, any preset's, as
# assettest.ps1's (not its shader validation, far too slow: see there), unless set
if ($Validate -and $env:SPEEDO_GRAPHICS_API -eq 'metal' -and -not $env:MTL_DEBUG_LAYER)
{
	$env:MTL_DEBUG_LAYER = '1'
}
# and on D3D12 (SPEEDO_GRAPHICS_API=d3d12) its debug layer, as assettest.ps1's
if ($Validate -and $env:SPEEDO_GRAPHICS_API -eq 'd3d12' -and -not $env:SPEEDO_D3D12_VALIDATION)
{
	$env:SPEEDO_D3D12_VALIDATION = '1'
}
# what fails a client's run besides its exit code, as assettest.ps1's client runs: a load's failure, a failed assert's
# errno line, the validation layer's messages (Metal's failed assertions, its command buffers' failures), the sanitizers'
# reports
$problemPattern = 'Failed to load (model|image|archive|environment)|\(errno: |VUID-|UNASSIGNED-|Validation (Error|Warning): |WARNING-CoreValidation-|ERROR: (Address|Thread)Sanitizer|runtime error: |WARNING: ThreadSanitizer|failed assertion `|Metal: command buffer .* failed'
# the Vulkan clients' driver, unless one is chosen: on macOS the mesa port's KosmicKrisp, as assettest.ps1 takes it. The
# Metal and D3D12 clients load none, so none is named for them (a Metal run named KosmicKrisp's until 2026-11-24, and
# skipped the ray query check as KosmicKrisp's)
$vulkan = $env:SPEEDO_GRAPHICS_API -eq 'vulkan'
if ($vulkan -and $IsMacOS -and -not $env:VK_DRIVER_FILES -and -not $env:VK_ICD_FILENAMES)
{
	$icd = Get-ChildItem -Path (Join-Path $root 'install/*/share/vulkan/icd.d/kosmickrisp_mesa_icd.*.json') -ErrorAction SilentlyContinue | Select-Object -First 1
	if ($icd) { $env:VK_DRIVER_FILES = $icd.FullName }
}
$driver = if ($vulkan) { "$env:VK_DRIVER_FILES$env:VK_ICD_FILENAMES" } else { '' }
# a sanitize or tsan preset's reports (which fail a client's run: $problemPattern), with stacks, symbolized by the host
# llvm's llvm-symbolizer, tsan's less its suppressions: as assettest.ps1 sets them for its client runs
if ($config -eq 'sanitize' -or $config -eq 'tsan')
{
	$symbolizer = Get-ChildItem -Path (Join-Path $root 'install/*/tools/llvm/llvm-symbolizer*') -ErrorAction SilentlyContinue | Select-Object -First 1
	if ($symbolizer -and -not $env:ASAN_SYMBOLIZER_PATH) { $env:ASAN_SYMBOLIZER_PATH = $symbolizer.FullName }
	if (-not $env:UBSAN_OPTIONS) { $env:UBSAN_OPTIONS = 'print_stacktrace=1' }
	# (and LeakSanitizer's less its suppressions: Slang's, see lsan-suppressions.txt)
	$lsanSuppressions = Join-Path $root 'lsan-suppressions.txt'
	if (-not $env:LSAN_OPTIONS -and (Test-Path $lsanSuppressions)) { $env:LSAN_OPTIONS = "suppressions=$lsanSuppressions" }
	if (-not $env:TSAN_OPTIONS)
	{
		$env:TSAN_OPTIONS = (@(
			if ($symbolizer) { "external_symbolizer_path=$($symbolizer.FullName)" }
			$suppressions = Join-Path $root 'tsan-suppressions.txt'
			if (Test-Path $suppressions) { "suppressions=$suppressions" }) -join ' ')
	}
	# (and the Vulkan loader's drivers kept loaded to the end, as assettest.ps1 keeps them: lavapipe's globals' blocks a
	# leak to LeakSanitizer otherwise)
	if (-not $env:VK_LOADER_DISABLE_DYNAMIC_LIBRARY_UNLOADING) { $env:VK_LOADER_DISABLE_DYNAMIC_LIBRARY_UNLOADING = '1' }
}
$kosmicKrisp = $driver -match 'kosmickrisp'
if ($vulkan) { Write-Host "driver: $(if ($driver) { $driver } else { 'the system''s' })" }
Write-Host "work dir: $Work"

# what every run pins, so that a capture is the same from run to run (see docs/visual-testing-plan.md, step 1)
$pinned = [ordered]@{
	SPEEDO_REPEATABLE = '1'
	SPEEDO_HEADLESS = '1'
	SPEEDO_UI = '0'
	SPEEDO_QUALITY = 'device' # (whatever View > Quality last saved in the user folder)
	SPEEDO_WINDOW_SIZE = $Size
	SPEEDO_AUTO_EXPOSURE = '0'
	SPEEDO_EXPOSURE = '0'
	SPEEDO_TIME_FRAME_SECONDS = '0.0166667'
	SPEEDO_YEAR = '2026'
	SPEEDO_DAY_OF_YEAR = '172'
	SPEEDO_TIME_OF_DAY = '10:30'
	SPEEDO_TIME_SPEED = '0' # (the time stood still: it advances by default)
	SPEEDO_LATITUDE = '57.7'
	# (the models on the checkered ground plane, without the ocean and the fog's banks the scene has by default)
	SPEEDO_OCEAN = '0'
	SPEEDO_GROUND_PLANE = '1'
	SPEEDO_GROUND_PATTERN = 'checker'
	SPEEDO_FOG_BANKS = '0'
	# (the pinhole, the default, pinned, without its glare's bloom: a prime has a focal length, vignetting, distortion and
	# depth of field the references' expectations don't have, and neither has the bloom; and balanced upscaling, at which
	# the thresholds were measured, where the default is performance: a check that needs another sets its own)
	SPEEDO_LENS = 'pinhole'
	SPEEDO_LENS_GLARE = '0'
	SPEEDO_UPSCALING = 'balanced'
}

# the checks: a scene (a model, an environment, settings), the reference's variables and the capture's, imagecompare's
# thresholds, and what the check needs of the driver
$checks = @(
	[ordered]@{
		# the traced shadows as the main pass takes them (a ray a pixel, filtered over the penumbra) against many rays a
		# pixel over the light's disk: their edges differ, their light doesn't. ShadowScene lit by neutral.hdr, whose
		# softbox is the first traced light (the sky's sun casts nothing soft in view). measured 2026-11-11 on
		# KosmicKrisp: 0.004 stops blurred, -0.002 stops of light (before the shadow cache's fix, the floor's shadows
		# missing: 0.03 blurred)
		Name = 'traced-shadows'
		Model = 'test-models/gltf/ShadowScene.gltf'
		Environment = 'test-assets/glTF-Sample-Environments/neutral.hdr'
		Frames = 8
		Reference = @{ SPEEDO_DEBUG_VIEW = 'traced-shadow-reference' }
		Capture = @{ SPEEDO_DEBUG_VIEW = 'traced-shadow' }
		Thresholds = @('--log-blurred', '0.015', '--ratio', '0.01')
	}
	[ordered]@{
		# the frame with the traced shadows' default mode (traced where the shadow atlas isn't sure, the atlas's
		# elsewhere) against every pixel traced (SPEEDO_TRACED_SHADOWS=all, no atlas): the same where the atlas is right.
		# traced-shadows can't tell an atlas gone wrong, its views both trace only where the atlas isn't sure. this one
		# found the shadow cache keeping tiles cleared while their pipelines were made (the floor's shadows missing: 1.8%
		# of the pixels past 16 levels); measured 2026-11-11 on KosmicKrisp with that fixed: 0.035% past 16 levels
		Name = 'shadow-atlas'
		Model = 'test-models/gltf/ShadowScene.gltf'
		Environment = 'test-assets/glTF-Sample-Environments/neutral.hdr'
		Frames = 8
		Reference = @{ SPEEDO_TRACED_SHADOWS = 'all' }
		Capture = @{}
		Thresholds = @('--over', '16:0.5', '--log-blurred', '0.01', '--ratio', '0.01')
	}
	[ordered]@{
		# the emissive surfaces' light as the main pass takes it (filtered, accumulated) against many independent
		# estimates a traced pixel, nothing reused: the same light, spread differently (the reference's blocks of traced
		# pixels), so blurred wide. the CornellBox's eight boxes and their lamps, at an equal frame count (both views dim
		# together over longer runs, to look into). measured 2026-11-11 on KosmicKrisp: 0.085 stops blurred over 24
		# pixels, +0.002 stops of light. 2026-12-04, low quality's every 8th pixel traced (through the BVHs; 80x45 of them
		# at the check's size): 0.094 and -0.016, where every 4th (SPEEDO_EMITTER_STRIDE=4) is 0.084 and -0.000; against
		# the reference at every pixel the filtered light is -0.014 at the 8th, -0.001 at the 4th, and at 1280x720 the
		# check's own -0.001 at the 8th: the coarser grid's at so small a picture, not light lost at the sizes it is for.
		# So the 4th pinned, for the devices whose quality is low too (no ray queries, macOS's runner): the picture's
		# ratio counts the sky over the boxes, the same in both views, so the 8th's deficit came out as large as the sky
		# was dark. Without ray queries on the RTX 4070 Ti SUPER, the boxes below row 131 alone: -0.047 stops at the 8th
		# under the sky of 6ad59abf's defaults and under the visibility, fog and clouds before them, the picture's -0.025
		# and -0.020 (CI's macOS -0.024, and -0.016 at 4f42188c, its sky brighter still); at the 4th -0.0013, the
		# picture's -0.0007
		Name = 'emitters'
		Model = 'test-assets/mcguire/CornellBox.zip'
		Frames = 32
		Variables = @{ SPEEDO_EMITTER_STRIDE = '4' }
		Reference = @{ SPEEDO_DEBUG_VIEW = 'emitters-reference' }
		Capture = @{ SPEEDO_DEBUG_VIEW = 'emitters' }
		Thresholds = @('--blur', '24', '--log-blurred', '0.2', '--ratio', '0.02')
	}
	[ordered]@{
		# temporal upscaling at native resolution against none: its edges and fine detail differ (the history's
		# reconstruction against the aliased frame), not its light. SheenChair, its fabric's fine texture (in the quick
		# tier's assets, which CI fetches). measured 2026-11-11 on KosmicKrisp and on lavapipe alike: 0.48% of the pixels
		# past 16 levels, 0.005 stops blurred, -0.004 stops of light
		Name = 'upscaling'
		Model = 'test-assets/glTF-Sample-Assets/Models/SheenChair/glTF/SheenChair.gltf'
		Frames = 32
		Reference = @{ SPEEDO_UPSCALING = 'off' }
		Capture = @{ SPEEDO_UPSCALING = 'native' }
		Thresholds = @('--over', '16:1.5', '--log-blurred', '0.02', '--ratio', '0.015')
	}
	[ordered]@{
		# a furnace's light against its emission: inside a closed box whose walls emit Le and reflect a diffuse albedo a,
		# the radiance is Le / (1 - a) everywhere, every bounce included, twice the emission at a = 0.5: +1 stop. the
		# indirect lighting's (the probes and the emitters as lights) against its emission alone, read linearly (the
		# camera inside, the linear tonemapper, no upscaling's history, an exposure that clips neither), held at what it
		# gives today so that a change shows, and to tighten as it improves. measured 2026-11-11: +0.881 stops at 256
		# frames on KosmicKrisp and lavapipe (the mesa port's, macOS) alike, 0.0002 apart (about 8% of the light missing;
		# on KosmicKrisp the emitters as lights alone +0.53, one bounce, 1 + a, being +0.58). it found the voxels' lighting
		# skipping most of them on lavapipe (the probes' light no further than the emission, +0.73), and a few blocks on
		# KosmicKrisp (+0.866): see ComputeGiLight's flags. 2026-11-23: +0.884 with the emitters' highlights on the untraced
		# specular (its walls' specular reflects their emission too), +0.896 on the gpu and +0.898 on lavapipe (Windows')
		# with the histories that average long in 32 bit floats (at half precision the light sank as they grew)
		# 2026-11-23: +0.930 on the gpu, from 64 frames on (+0.929) to 4000 (+0.931), since a cold start's cache takes none
		# of the probes' light once its window is full, traces every block and bounces from the 4th frame
		# 2026-11-29: +0.975 on the gpu, with the indirect lighting's albedo all a surface reflects (GiReflectance): the
		# walls, a glTF dielectric of base color 0.5 with the default specular, reflect about 0.54 over the hemisphere,
		# not 0.5, so their furnace is +1.13 stops, which this comes nearer to
		# 2026-12-01: +0.927, the diffuse under the specular taking what the specular doesn't reflect, whatever the light
		# (SurfaceUnderSpecular, as Cycles' layers), and the bounce the same over the hemisphere: at roughness 1 the
		# specular's share is 1 to 2% (its masking keeps a third of a white specular's), so the walls reflect 0.507 to
		# 0.510, not 0.54 (the Fresnel's mean, which the bounce passed on, the shading's diffuse under the indirect light
		# taking all of the light), and their furnace is about +1.03 stops: the rest of the gap is the emitters' and the
		# indirect lighting's own
		# 2026-12-03: +1.020, in a black environment (uniform:0,0,0). the reference, without the indirect lighting, took the
		# sky's light as its stand-in for it, through the box's walls (the surfaces' ambient and the fog's): 0.093 stops of
		# the emission without the clouds, 0.146 with them (the clouds on by default, CI's +0.874), the capture none of it
		Name = 'furnace'
		Model = 'test-models/gltf/FurnaceInterior.gltf'
		Frames = 256
		Variables = @{ SPEEDO_CAMERA = '0,0,0,0,0'; SPEEDO_TONEMAPPER = 'linear'; SPEEDO_EXPOSURE = '-3'; SPEEDO_UPSCALING = 'off'; SPEEDO_AUTOLOAD_ENVIRONMENT = 'uniform:0,0,0' }
		Reference = @{ SPEEDO_GI = '0'; SPEEDO_EMISSIVE_LIGHTS = '0' }
		Capture = @{}
		Thresholds = @('--expect-ratio', '1.020', '--ratio', '0.03')
	}
	[ordered]@{
		# the hardware ray queries against the software BVH (every ray the BVHs answer: the traced shadows, the indirect
		# lighting's, the emitters'): the same scene, the same rays. ShadowScene lit by neutral.hdr. measured 2026-11-11
		# on lavapipe (macOS): 0.0004% of the pixels past 16 levels, 0.0001 stops blurred, -0.00002 of light, within the
		# driver's own run to run differences. the final gather's rays every second pixel each way in both: left to the
		# device, which gives the BVHs a ray every fourth (Scene::GetGatherStride), the two differ by their rays' count,
		# 0.49% of the pixels past 16 levels and 0.0085 stops blurred on the Apple M4 Pro (Metal)
		Name = 'ray-queries'
		Model = 'test-models/gltf/ShadowScene.gltf'
		Environment = 'test-assets/glTF-Sample-Environments/neutral.hdr'
		Frames = 8
		Reference = @{ SPEEDO_RAY_QUERY = '0'; SPEEDO_GI_GATHER_STRIDE = '2' }
		Capture = @{ SPEEDO_RAY_QUERY = '1'; SPEEDO_GI_GATHER_STRIDE = '2' }
		Thresholds = @('--over', '16:0.1', '--log-blurred', '0.005', '--ratio', '0.005')
		NeedsRayQueries = $true
	}
	[ordered]@{
		# the sea standing still (the time stopped, upscaling's history off), each of the last frames against the next:
		# they differ by the frame's noise alone. one run (Consecutive: its last n frames, the frame slots' 4 and one).
		# OceanPier at its pier, the foam and the glints the near water shows. it holds what a driver miscompiling the
		# sea's loops broke (docs/notes/core.md, "Shader loops": the foam and the tiling in 8-pixel blocks, flickering over
		# the frame slots). measured 2026-12-22 at 640x360 on the RTX 4070 Ti SUPER, the worst of the 4 pairs: Vulkan
		# 0.0069% of the pixels past 16 levels, 0.0060 stops blurred; D3D12 0.0052%, 0.0056; lavapipe (Windows', validated,
		# 182 s) 0.0074%, 0.0061; with the loops [unroll] on driver 621.47's Vulkan (before a305bda9) every pair failed,
		# 2.7 to 8.0% past 16 levels, 0.045 to 0.170 blurred
		# the Apple M4 Pro (Metal) is noisier in the open sea's reflections: at most 0.095% past 16 levels, 0.109% with the glare on
		# rough surfaces in the indirect lighting's clips (46d44ee32), the same in every run: hence 0.2%
		Name = 'sea-stability'
		Model = 'test-models/gltf/OceanPier.gltf'
		Frames = 48
		Consecutive = 5
		Variables = @{
			SPEEDO_OCEAN = '1'; SPEEDO_GROUND_PLANE = '0'; SPEEDO_UPSCALING = 'off'; SPEEDO_OCEAN_TIME = '1835.335'; SPEEDO_EXPOSURE = '1'
			SPEEDO_CAMERA = '3.1291,9.6638,18.8111,28.195,14.800'; SPEEDO_FOCAL_LENGTH = '24.84'
		}
		Capture = @{}
		Thresholds = @('--over', '16:0.2', '--log-blurred', '0.02')
	}
	# the research checks: a scene of the glTF research set (research-files.txt's, which the quick tier names) against
	# its path tracer's reference (Image: Blender Cycles', thousands of samples a pixel), scaled to the capture's size
	# (imagecompare --fit), in the conditions of its conversion.yaml, which the client reads (Conditions: the exposure
	# theirs, not pinned; docs/research-scenes-plan.md, step 10): one client run, the renderer's approximations measured
	# against the light's, held where they are, not where they would pass. the camera's own effects off, as
	# researchcompare.ps1 renders them, native size
	[ordered]@{
		# a closed box lit by its emissive ceiling alone (no environment): the emitters' light and its bounces between
		# the red and green walls (the indirect lighting), the boxes' soft shadows. 256 frames, the indirect lighting
		# settled (64: 0.29 stops blurred, -0.22 of light; 128: 0.20, -0.16; 512: 0.10, -0.05, on an RTX 4070 Ti SUPER).
		# measured 2026-11-23: on lavapipe (Windows') 0.108 stops blurred, -0.063 of light, 103 s; on the gpu, Vulkan
		# 0.115, -0.069; D3D12 0.118, -0.074. with the histories that average long in 32 bit floats: lavapipe 0.096, -0.036;
		# the gpu 0.103, -0.044. the emitters' light at every 4th pixel on every device, as the emitters check's (low
		# quality, a device without ray queries, takes every 8th: on Metal without them 0.161 blurred, past the threshold;
		# at every 4th 0.140)
		Name = 'research-cornell-box'
		Model = 'test-assets/gltf-research-scenes/files/scenes/cornell-box/gltf/cornell_box_extended.gltf'
		Image = 'test-assets/gltf-research-scenes/files/scenes/cornell-box/gltf/cornell-box.png'
		Size = '256x256'
		Frames = 256
		Conditions = $true
		Variables = @{ SPEEDO_LENS_GLARE = '0'; SPEEDO_MOTION_BLUR = '0'; SPEEDO_GRAIN = '0'; SPEEDO_UPSCALING = 'native'; SPEEDO_EMITTER_STRIDE = '4' }
		Capture = @{}
		Thresholds = @('--log-blurred', '0.15', '--expect-ratio', '-0.04', '--ratio', '0.08')
	}
	[ordered]@{
		# a test ball's coated and rough metal under a panorama (the set's sunflowers, at its strength): the
		# environment's light, its reflections, the clear coat. measured 2026-11-23: on lavapipe (Windows') 0.074 stops
		# blurred, -0.036 of light, 53 s; on the gpu, Vulkan 0.076, -0.039; D3D12 the same
		Name = 'research-material-testball'
		Model = 'test-assets/gltf-research-scenes/files/scenes/material-testball/gltf/material_testball_extended.gltf'
		Image = 'test-assets/gltf-research-scenes/files/scenes/material-testball/gltf/material-testball.png'
		Size = '320x180'
		Frames = 64
		Conditions = $true
		Variables = @{ SPEEDO_LENS_GLARE = '0'; SPEEDO_MOTION_BLUR = '0'; SPEEDO_GRAIN = '0'; SPEEDO_UPSCALING = 'native' }
		Capture = @{}
		Thresholds = @('--log-blurred', '0.11', '--expect-ratio', '-0.04', '--ratio', '0.06')
	}
)

# a check's asset: relative to resources/, as the autoloads take them, but test-assets/ where SPEEDO_TEST_ASSETS puts them
# elsewhere (CI's, see fetch-test-assets.ps1), as an absolute path, which the autoloads take as it is
function Resolve-Asset([string] $Path)
{
	if ($env:SPEEDO_TEST_ASSETS -and $Path.StartsWith('test-assets/'))
	{
		return Join-Path $env:SPEEDO_TEST_ASSETS $Path.Substring('test-assets/'.Length)
	}
	return $Path
}

# one client run (a check's side: the reference's or the capture's): the scene's variables, its side's, and the pinned
# ones, started in user profile dir user (Start-Capture), and once it ended or ran past its time, its log gathered and
# whether it captured (Complete-Capture: the run's Ok, what it says in the check's Lines)
function New-Capture($Entry, [string] $Side, [hashtable] $Variables)
{
	[pscustomobject]@{
		Entry = $Entry; Side = $Side; Variables = $Variables; Process = $null; Start = $null; Done = $false; Ok = $false
		Capture = (Join-Path $Entry.Directory "$Side.bmp"); Log = (Join-Path $Entry.Directory "$Side.log")
	}
}

function Start-Capture($Run, [string] $User)
{
	$check = $Run.Entry.Check
	$log = $Run.Log
	Remove-Item -LiteralPath $Run.Capture -ErrorAction SilentlyContinue
	Remove-Item -Path ($Run.Capture -replace '\.bmp$', '-*.bmp') -ErrorAction SilentlyContinue
	$set = [ordered]@{}
	foreach ($name in $pinned.Keys) { $set[$name] = $pinned[$name] }
	# a research check's model in its own conditions: its exposure its conversion.yaml's (set variables come first)
	if ($check.Conditions) { $set.Remove('SPEEDO_AUTO_EXPOSURE'); $set.Remove('SPEEDO_EXPOSURE') }
	if ($check.Size) { $set.SPEEDO_WINDOW_SIZE = $check.Size }
	$set.SPEEDO_AUTOLOAD_MODEL = Resolve-Asset $check.Model
	$set.SPEEDO_AUTOLOAD_EXIT = "$($check.Frames)"
	$set.SPEEDO_CAPTURE = $Run.Capture
	if ($check.Consecutive) { $set.SPEEDO_CAPTURE_COUNT = "$($check.Consecutive)" }
	if ($check.Environment) { $set.SPEEDO_AUTOLOAD_ENVIRONMENT = Resolve-Asset $check.Environment }
	# the scene's own settings (both runs'), then the side's
	if ($check.Variables) { foreach ($name in $check.Variables.Keys) { $set[$name] = $check.Variables[$name] } }
	foreach ($name in $Run.Variables.Keys) { $set[$name] = $Run.Variables[$name] }
	# -Validate: this client's layer messages in a file of their own, appended to its log after it
	if ($validating)
	{
		Remove-Item -LiteralPath "$log.validation" -ErrorAction SilentlyContinue
		$set.VK_KHRONOS_VALIDATION_LOG_FILENAME = "$log.validation"
	}
	foreach ($name in $set.Keys) { [Environment]::SetEnvironmentVariable($name, $set[$name]) }
	try
	{
		$Run.Process = Start-Process -FilePath $clientExe -ArgumentList '-u', "`"$User`"" -WorkingDirectory $root -PassThru -NoNewWindow `
			-RedirectStandardOutput $log -RedirectStandardError "$log.stderr"
	}
	finally
	{
		foreach ($name in $set.Keys) { [Environment]::SetEnvironmentVariable($name, $null) }
	}
	$null = $Run.Process.Handle
	$Run.Start = Get-Date
	if (-not $Run.Entry.Start) { $Run.Entry.Start = $Run.Start }
	# the system kept from idle sleep while the client runs (macOS): asleep, it stops the client, whose crash watch then
	# reports a hang on waking (as the quick tier's clients did, 2026-11-13, see assettest.ps1's Invoke-ClientRuns)
	if ($IsMacOS -and (Get-Command caffeinate -ErrorAction SilentlyContinue))
	{
		$null = Start-Process -FilePath caffeinate -ArgumentList '-i', '-w', $Run.Process.Id
	}
}

# whether a run is still going: not ended and within its time
function Test-CaptureRunning($Run)
{
	-not $Run.Process.HasExited -and ((Get-Date) - $Run.Start).TotalSeconds -le $TimeoutSeconds
}

function Complete-Capture($Run)
{
	$Run.Done = $true
	$Run.Entry.End = Get-Date
	$log = $Run.Log
	$lines = $Run.Entry.Lines
	if (-not $Run.Process.HasExited)
	{
		$lines.Add("  $($Run.Side) timed out after $TimeoutSeconds s (log: $log)")
		# (one that doesn't end when killed: the gpu wedged, and every check after would hang as well)
		if (-not (Stop-Client $Run.Process))
		{
			Write-GpuWedged $Run.Process $log
			$script:wedged = "$($Run.Entry.Check.Name)"
		}
		return
	}
	# one log: what the client printed to stdout, then to stderr, then the validation layer's messages
	foreach ($part in "$log.stderr", "$log.validation")
	{
		if (Test-Path -LiteralPath $part)
		{
			Get-Content -LiteralPath $part | Add-Content -LiteralPath $log
			Remove-Item -LiteralPath $part -ErrorAction SilentlyContinue
		}
	}
	if ($Run.Process.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $Run.Capture))
	{
		$lines.Add("  $($Run.Side) failed (exit $($Run.Process.ExitCode), log: $log)")
		return
	}
	$problems = @(Select-String -LiteralPath $log -Pattern $problemPattern | ForEach-Object Line | Group-Object | Sort-Object Name |
		Select-Object -First 5 | ForEach-Object { '      {0,5} {1}' -f $_.Count, $_.Name })
	if ($problems.Count -gt 0)
	{
		$lines.Add("  $($Run.Side) failed (log: $log):")
		$problems | ForEach-Object { $lines.Add($_) }
		return
	}
	$Run.Ok = $true
}

# a check whose runs all ended: compared, its result added to its lines (and counted)
function Complete-Check($Entry)
{
	$check = $Entry.Check
	$directory = $Entry.Directory
	$lines = $Entry.Lines
	$Entry.Done = $true
	$seconds = [int]($Entry.End - $Entry.Start).TotalSeconds
	if (@($Entry.Runs | Where-Object { -not $_.Ok }).Count -gt 0)
	{
		$lines.Add("FAIL $($check.Name) ($seconds s): a client failed")
		$script:failed++
		return
	}
	# without ray queries the capture traced through the BVHs as the reference did: nothing was compared
	if ($check.NeedsRayQueries -and -not (Select-String -LiteralPath (Join-Path $directory 'capture.log') -Pattern 'ray query structures' -Quiet))
	{
		$lines.Add("SKIP $($check.Name) ($seconds s): the device has no ray queries")
		$script:ran--
		return
	}
	# a run's consecutive frames: each against the next, the check failing on any pair, the worst pair's measures said
	if ($check.Consecutive)
	{
		$frames = @(Get-ChildItem -Path (Join-Path $directory 'capture-*.bmp') | Sort-Object Name)
		if ($frames.Count -ne $check.Consecutive)
		{
			$lines.Add("FAIL $($check.Name) ($seconds s): $($frames.Count) frames captured, not $($check.Consecutive)")
			$script:failed++
			return
		}
		$pairFailed = $false
		$worst = $null
		$worstBlurred = -1.0
		$report = [System.Collections.Generic.List[string]]::new()
		for ($it = 1; $it -lt $frames.Count; $it++)
		{
			$output = & $compareExe $frames[$it - 1].FullName $frames[$it].FullName '--diff' (Join-Path $directory "differences-$it.bmp") @($check.Thresholds)
			if ($LASTEXITCODE -ne 0) { $pairFailed = $true }
			$report.Add("$($frames[$it - 1].Name) against $($frames[$it].Name):")
			$output | ForEach-Object { $report.Add($_) }
			# (the worst by the blurred mean |log2| luminance difference)
			$blurred = $null
			foreach ($line in $output) { if ($line -match '([0-9.]+) blurred over') { $blurred = [double]$Matches[1] } }
			if ($null -ne $blurred -and $blurred -gt $worstBlurred)
			{
				$worstBlurred = $blurred
				$worst = "$($frames[$it - 1].BaseName) to $($frames[$it].BaseName): " + (($output | Where-Object { $_ -match 'pixels past 16 levels|^mean \|log2\||^FAIL' }) -join '; ')
			}
		}
		$report | Set-Content -LiteralPath (Join-Path $directory 'compare.txt')
		$lines.Add("$(if ($pairFailed) { 'FAIL' } else { 'PASS' }) $($check.Name) ($seconds s): the worst pair, $worst")
		if ($pairFailed) { $script:failed++ }
		return
	}
	$arguments = @((Join-Path $directory 'reference.bmp'), (Join-Path $directory 'capture.bmp'), '--diff', (Join-Path $directory 'differences.bmp')) + $check.Thresholds
	# the image scaled to the capture's size, kept as reference.bmp
	if ($check.Image)
	{
		$image = Resolve-Asset $check.Image
		if (-not [IO.Path]::IsPathRooted($image)) { $image = Join-Path $root "resources/$image" }
		$arguments[0] = $image
		$arguments += @('--fit', (Join-Path $directory 'reference.bmp'))
	}
	$output = & $compareExe @arguments
	$exitCode = $LASTEXITCODE
	$output | Set-Content -LiteralPath (Join-Path $directory 'compare.txt')
	$summary = ($output | Where-Object { $_ -match '^mean \|log2\||^mean luminance ratio|^FAIL' }) -join '; '
	if ($exitCode -eq 0)
	{
		$lines.Add("PASS $($check.Name) ($seconds s): $summary")
	}
	else
	{
		$lines.Add("FAIL $($check.Name) ($seconds s): $summary")
		$script:failed++
	}
}
$failed = 0
$ran = 0
$wedged = $null
# the gpu's lock (macOS: see gpu.ps1), alone where a check to run takes ray queries (SPEEDO_RAY_QUERY=1, which the ray
# query check's capture sets, runs on macOS only with it set), held to the end
$alone = Test-GpuAlone
Enter-GpuLock 'visualtest' $alone
# how many clients at once: -Jobs, or as many as the machine takes (assettest.ps1's bounds); one where they take ray
# queries on macOS (which restart the gpu when other gpu work runs beside them, see gpu.ps1)
if ($Jobs -le 0)
{
	$Jobs, $jobsReasons = Get-ClientJobs
	Write-Host "visualtest: $Jobs clients at once (the least of $jobsReasons; -Jobs <n> to choose)"
}
$Jobs = [Math]::Max(1, $Jobs)
if ($alone -and $Jobs -gt 1)
{
	Write-Host "Ray queries on macOS (SPEEDO_RAY_QUERY=1): the clients one at a time (-Jobs $Jobs asked for)"
	$Jobs = 1
}

# the checks to run (the others skipped, said at once) and their client runs: a research check's capture alone, the
# others' reference and capture
$entries = [System.Collections.Generic.List[object]]::new()
$queue = [System.Collections.Generic.List[object]]::new()
foreach ($check in $checks)
{
	if ($Only -and $check.Name -notin $Only) { continue }
	if ($check.Name -in $Skip)
	{
		Write-Host "SKIP $($check.Name) (-Skip)"
		continue
	}
	if ($check.NeedsRayQueries -and $kosmicKrisp)
	{
		Write-Host "SKIP $($check.Name) (ray queries on KosmicKrisp: run it on lavapipe)"
		continue
	}
	# ray queries off (SPEEDO_RAY_QUERY=0: D3D12's WARP, whose ray queries crash in its own threads, see
	# docs/backends-plan.md): nothing to compare the BVHs with
	if ($check.NeedsRayQueries -and $env:SPEEDO_RAY_QUERY -eq '0')
	{
		Write-Host "SKIP $($check.Name) (SPEEDO_RAY_QUERY=0)"
		continue
	}
	# on Metal only where SPEEDO_RAY_QUERY=1 asks for it, as the client takes ray queries on macOS: Metal's ray tracing
	# restarts the gpu now and then on macOS 27 (see docs/notes/indirect-lighting.md)
	if ($check.NeedsRayQueries -and $env:SPEEDO_GRAPHICS_API -eq 'metal' -and $env:SPEEDO_RAY_QUERY -ne '1')
	{
		Write-Host "SKIP $($check.Name) (Metal's ray tracing restarts the gpu on macOS 27: SPEEDO_RAY_QUERY=1 to run it)"
		continue
	}
	$ran++
	$directory = Join-Path $Work $check.Name
	New-Item -ItemType Directory -Force -Path $directory | Out-Null
	$entry = [pscustomobject]@{
		Check = $check; Directory = $directory; Runs = @(); Start = $null; End = $null; Done = $false
		Lines = [System.Collections.Generic.List[string]]::new()
	}
	# a research check's reference is its image, a consecutive check's its own frames, the others' a run of their own
	$entry.Runs = @(if (-not $check.Image -and -not $check.Consecutive) { New-Capture $entry 'reference' $check.Reference }) + @(New-Capture $entry 'capture' $check.Capture)
	$entries.Add($entry)
	foreach ($run in $entry.Runs) { $queue.Add($run) }
}
# the longest first (by their frames), so that the end isn't one long check's alone
$sorted = @($queue | Sort-Object -Stable -Property @{ Expression = { $_.Entry.Check.Frames }; Descending = $true })
$queue.Clear()
foreach ($run in $sorted) { $queue.Add($run) }

# a run that ended: completed, and its check where it was the last of its runs
function Complete-Run($Run)
{
	Complete-Capture $Run
	if (-not $Run.Entry.Done -and @($Run.Entry.Runs | Where-Object { -not $_.Done }).Count -eq 0)
	{
		Complete-Check $Run.Entry
	}
}

# each worker's user profile dir: <work>/user alone at one at a time, else <work>/user-<n>, a new one made from
# <work>/user, so that its caches are warm; where there is none, the shortest run first, alone, warms it (every worker
# making the pipelines at once, cold, takes longer than one then the rest, as assettest.ps1's warm-up found)
$shared = Join-Path $Work 'user'
$users = @{}
foreach ($worker in 1..$Jobs) { $users[$worker] = if ($Jobs -eq 1) { $shared } else { Join-Path $Work "user-$worker" } }
$missing = @(1..$Jobs | Where-Object { $Jobs -gt 1 -and -not (Test-Path -LiteralPath $users[$_]) })
if ($missing.Count -gt 0)
{
	if (-not (Test-Path -LiteralPath $shared) -and $queue.Count -gt 0)
	{
		$first = $queue[$queue.Count - 1]
		$queue.RemoveAt($queue.Count - 1)
		Start-Capture $first $shared
		while (Test-CaptureRunning $first) { Start-Sleep -Milliseconds 200 }
		Complete-Run $first
	}
	if (Test-Path -LiteralPath $shared)
	{
		foreach ($worker in $missing)
		{
			if ($IsMacOS) { & cp -c -R $shared $users[$worker] }
			else { Copy-Item -LiteralPath $shared -Destination $users[$worker] -Recurse }
		}
	}
}

# the runs, $Jobs at once, each on a free worker; the checks' results printed in their order as they are done
$running = @{}
$printed = 0
while (-not $wedged)
{
	foreach ($worker in 1..$Jobs)
	{
		$run = $running[$worker]
		if ($run -and -not (Test-CaptureRunning $run))
		{
			Complete-Run $run
			$running.Remove($worker)
			$run = $null
			if ($wedged) { break }
		}
		if (-not $run -and $queue.Count -gt 0)
		{
			$next = $queue[0]
			$queue.RemoveAt(0)
			Start-Capture $next $users[$worker]
			$running[$worker] = $next
		}
	}
	while ($printed -lt $entries.Count -and $entries[$printed].Done)
	{
		$entries[$printed].Lines | ForEach-Object { Write-Host $_ }
		$printed++
	}
	if ($running.Count -eq 0 -and $queue.Count -eq 0) { break }
	Start-Sleep -Milliseconds 200
}
# a client that didn't end when killed: the gpu wedged, and every client after would hang as well. the others running
# stopped, what ended printed
if ($wedged)
{
	foreach ($run in @($running.Values)) { $null = Stop-Client $run.Process }
	for (; $printed -lt $entries.Count; $printed++) { $entries[$printed].Lines | ForEach-Object { Write-Host $_ } }
	Write-Host "STOP: the gpu wedged in ${wedged}: reboot, then run again"
	exit 3
}
Write-Host "visual: $($ran - $failed) pass, $failed fail."
exit $(if ($failed -gt 0) { 1 } else { 0 })
