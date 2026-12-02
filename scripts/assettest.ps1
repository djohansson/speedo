<#
.SYNOPSIS
Tests model and image loading on a set of assets.

.DESCRIPTION
The test sets are downloaded by scripts/fetch-test-assets.ps1, which prints their paths:
  scripts/assettest.ps1 -Client (scripts/fetch-test-assets.ps1)

Zip archives are extracted to <work>/assets/<archive name> (the work dir defaults to a new temporary dir, and is kept).
Then build/<preset>/assettest imports every model (.obj, .gltf, .glb) and image the way the client does and checks the
results (see src/tools/assettest.cpp). With -Client, the client also loads each model (and the first image next to it)
through the full load + upload + draw path, and a zip archive of several models (a set of variants), or a subdirectory
of a directory with several (e.g. a gltf sample model's encodings), as one, side by side (files the importers don't
support are skipped there), with a user profile dir under <work>, and fails a model if the client crashes or prints
load failures, failed asserts, validation errors (a debug preset's clients load the validation layer themselves; with
-Validate, any preset's, see below) or sanitizer reports (a sanitize preset: asan and ubsan; a tsan preset: tsan).
-ClientOnly skips the assettest run (which is slow with a debug preset). The client runs are made on every graphics api
the platform's client has (-GraphicsApi, default: vulkan and d3d12 on Windows, vulkan and metal on macOS, vulkan on
Linux; SPEEDO_GRAPHICS_API's alone where it is set), each run once per api (its label suffixed by the api but Vulkan's),
so that the quick tier tests each backend (the user's ask, 2026-11-15). The client needs a vulkan driver: set
VK_DRIVER_FILES etc. as for running it by hand (on macOS the mesa port's KosmicKrisp is the default, from the install
tree). On macOS the display is woken and kept awake while the clients run (glfw finds no monitors while it sleeps);
with -Headless only the system is (idle sleep stops the clients).

-Validate loads the validation layer into a profile or release preset's clients through the environment
(VK_INSTANCE_LAYERS, and its settings as VK_KHRONOS_VALIDATION_* variables, those a debug client gives it in code: see
src/rhi/vulkan/instance.cpp), each client's messages written to a file of its own (<log>.validation, then appended to
its log, which is checked as above): without a messenger of the client's the layer prints them itself, and only to a
file once the crash reports make one (on NVIDIA). What a debug client checks besides (asserts, rhi's object tracking) it
doesn't. The quick tier runs so, a profile preset with -Validate, rather than profile and then debug. With
SPEEDO_GRAPHICS_API=metal (the clients on the Metal backend) -Validate sets Metal's api validation instead
(MTL_DEBUG_LAYER=1, any preset's), which stops a client at what it finds (a failed assertion: the run fails), and a
command buffer's failure the client reports fails it too; not Metal's shader validation (MTL_SHADER_VALIDATION=1, by
hand: ShadowScene's 30 frames took 328 s with it, 2 without). On D3D12 it sets D3D12's debug layer
(SPEEDO_D3D12_VALIDATION=1, any preset's: Windows' Graphics Tools, setup.ps1 with SPEEDO_D3D12_DEBUG_LAYER=1), whose
errors and warnings the clients print as 'D3D12 Validation Error' or 'Warning', which fail the run. Each api's run its
own (see -GraphicsApi), unless the variable is set.

Client runs go -Jobs at once (by default as many as the machine's cores, memory and gpu memory take, each over what a
client takes of it, the least of them: 11 on a 32-thread machine with 64 GB and a 16 GB gpu, printed with its bounds;
see Get-ClientJobs. one with KosmicKrisp's ray queries, which the client asks for only with
SPEEDO_RAY_QUERY=1 on macOS, and which made the gpu restart and the machine panic when several clients traced at once), each worker with a user profile dir of its own under <work> (user-1 to
user-N), and a model to the same worker (by a hash of its name), whose caches stay warm, each worker's longest first (by
what they took last time, <work>/logs/<preset>/durations.tsv); a worker with none of its own left takes the shortest
of the busiest worker's (the most time left), so that the end of a run isn't one worker's alone. A new worker's dir
starts as a copy of <work>/user (on macOS a copy-on-write clone), or of a worker's already there, warm too: in a new work
dir a first client a graphics api (the warm-up, with the sky alone) compiles the shaders and makes the pipelines into
<work>/user, once, rather than every worker at once (four cold compiles side by side took a sanitize build's clients past
the timeout). Results are printed in the order of a serial run. assettest checks its models and images on all of the cpu's threads.

Inputs are directories, zip archives and panoramas (.hdr). scripts/fetch-test-assets.ps1 -Quick prints a smaller set,
a model or two per feature, for iterating.

The client runs scripts/test-assets/splitscreen.txt names (by label: client-<label>.log) go again in split screen, a 2x2
grid of views turned apart about the model (SPEEDO_LAYOUT=2x2 SPEEDO_CAMERA_VIEWS=around, as <label>-splitscreen): each
view has its own exposure, shadow cascades and indirect lighting clips. Those scripts/test-assets/norayqueries.txt names
go again without ray queries (SPEEDO_RAY_QUERY=0, as <label>-norayqueries: the shaders' BVHs tracing the rays), so that
the shaders' variant without them compiles and draws too.

-Headless runs the clients without a display (SPEEDO_HEADLESS=1: glfw's null platform, no surface or swapchain, the
frames drawn into an image): with a locked screen, or on a runner without one (a cpu driver such as lavapipe). The display
isn't woken then. Not with -Presentation, which tests what headless clients don't have.

-Captures <dir> saves each client run's last frame as <dir>/<label>.bmp (SPEEDO_CAPTURE; not the presentation tests'),
for scripts/quickcompare.ps1 to compare with the references (the visual A/B check, docs/visual-testing-plan.md): the
runs pinned so that a frame repeats (SPEEDO_REPEATABLE=1, the date, time and place, a fixed time step for the sky, the animations paused, a manual exposure,
no grain, motion blur or glare), without the ui, at -CaptureSize (default 480x270), unsettled (the exit's 30 frames).

-Presentation also runs the client through View > Presentation's options and fullscreen switches (SPEEDO_PRESENTATION_TEST:
exclusive and borderless fullscreen in and out under each present mode and several image counts, resizes; on the
primary monitor, then the second, if there is one), after the other client runs and one at a time: they take over the
display, in the foreground. A run fails if a frame isn't drawn for 10 seconds (a hang), or as the other runs do. Inputs
are optional with it.

The preset defaults to the first configured release preset (else any) in build/. The client exits SPEEDO_AUTOLOAD_EXIT
(default 30) frames after its loads have finished, and is killed after ASSETTEST_CLIENT_TIMEOUT (default 600) seconds.

Exits with 1 if anything failed. Logs are kept under <work>/logs/<preset>.

.EXAMPLE
scripts/assettest.ps1 -ClientOnly -Preset arm64-osx-clang-debug -Work /tmp/work (scripts/fetch-test-assets.ps1)
#>
# the named parameters aren't positional: everything else is an input
[CmdletBinding(PositionalBinding = $false)]
param(
	[switch] $Client,
	[switch] $ClientOnly,
	[switch] $Presentation,
	[switch] $Headless,
	[switch] $Validate,
	[string[]] $GraphicsApi,
	[string] $Preset,
	[string] $Work,
	[int] $Jobs = 0, # 0: from the machine's resources (see Get-ClientJobs)
	[string] $Captures,
	[string] $CaptureSize = '480x270',
	[Parameter(ValueFromRemainingArguments = $true)] [string[]] $Inputs
)
# the gpu's lock and stopping a client past its time (Enter-GpuLock, Stop-Client: see gpu.ps1)
. (Join-Path $PSScriptRoot 'gpu.ps1')
# the clients don't record Tracy's events (SPEEDO_TRACY=0, see core/profiling.h): a profile build's grew their memory
# by about 65 MB a second, kept for a profiler that never connects
if (-not $env:SPEEDO_TRACY) { $env:SPEEDO_TRACY = '0' }
# and they wait 60 s before reporting a hang, not the client's 20 (SPEEDO_GPU_HANG_TIMEOUT): as many validated clients
# at once as the machine holds stall each other when they start together. on D3D12 (the debug layer on, 11 clients, an
# RTX 4070 Ti SUPER's 16 GB at 13) a client's draw thread stood for 15 to 20 s a couple of seconds after its model was
# in, nothing in flight, and went on: one client in 61 or 122 was reported hung in most runs after a shader change
# (signature 02295a514e8db0f7, another model each time, each passing alone), none with the longer wait, where the
# stalled ones passed in 35 to 38 s for the others' 25
if (-not $env:SPEEDO_GPU_HANG_TIMEOUT) { $env:SPEEDO_GPU_HANG_TIMEOUT = '60' }

$ErrorActionPreference = 'Stop'

if ($ClientOnly)
{
	$Client = $true
}
if ($Headless)
{
	if ($Presentation)
	{
		[Console]::Error.WriteLine('-Headless: the presentation tests need a display (a surface, a swapchain, fullscreen)')
		exit 1
	}
	$env:SPEEDO_HEADLESS = '1'
}
if ($Presentation)
{
	$Client = $true
	if (-not $Inputs -or $Inputs.Count -eq 0)
	{
		$ClientOnly = $true
		$Inputs = @()
	}
}
$check = -not $ClientOnly

# how many clients run at once by default: as many as the machine's resources take, each bound the resource over what
# a client takes of it, the least of them, 1 to 16. measured on the quick tier's clients (validated, headless, both
# apis, warm; 2026-11-15, 32 logical cores, 64 GB, RTX 4070 Ti SUPER of 16 GB): 4 at once took 120 s, 8 103 s, 12 88 s,
# no resource saturated (the cpu 30, 39 and 49% on average, each client slower alongside more: the summed clients 465,
# 711 and 944 s, the shared gpu and its driver's work at a client's start, not looked into further); a client takes
# about 3.5 GB of memory (7.4 at most, while it compiles the shaders) and about 1 GB of the gpu's (2.1 at most; 13.5 GB
# in all at 12). a gpu's own memory where it has its own (a discrete gpu's, found on Windows in the display adapters'
# registry, on Linux in an amd gpu's sysfs or nvidia-smi); a gpu that shares the system's (Apple's, lavapipe's) takes
# from the memory's bound instead
function Get-ClientJobs
{
	$kCoresPerClient = 2
	# (a client peaks at about 7 GB, the user saw on Windows, 2026-11-19, not all at once: at 4.0, 11 clients at once on a
	# 63 GB machine were too many for it; at 5.5, 10)
	$kMemoryPerClientGB = 5.5
	$kMemoryReserveGB = 8.0 # the system's and the other processes'
	# (a client of Sponza alone peaks at 1.8 GB of gpu memory and 0.2 shared; 10 at once of the quick set took 29 GB, twice
	# a 16 GB gpu's, and crawled, paged, till they timed out, and 5 at once 23.3: the user's measures, 2026-11-19, who
	# chose 4 at once there. at 1.2, 11 at once)
	$kGpuMemoryPerClientGB = 3.4
	$kGpuMemoryReserveGB = 2.0 # the desktop's and the other processes'

	$cores = [Environment]::ProcessorCount
	$memoryGB = 0.0
	$gpuMemoryGB = 0.0
	try
	{
		if ($IsWindows)
		{
			$memoryGB = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB
			# each display adapter's memory size (64 bits, where Win32_VideoController's AdapterRAM stops at 4 GB)
			$class = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
			foreach ($adapter in Get-ChildItem $class -ErrorAction SilentlyContinue)
			{
				$size = (Get-ItemProperty $adapter.PSPath -Name 'HardwareInformation.qwMemorySize' -ErrorAction SilentlyContinue).'HardwareInformation.qwMemorySize'
				if ($size) { $gpuMemoryGB = [Math]::Max($gpuMemoryGB, [double]$size / 1GB) }
			}
		}
		elseif ($IsMacOS)
		{
			$memoryGB = [double](& sysctl -n hw.memsize) / 1GB
		}
		else
		{
			$line = Get-Content /proc/meminfo | Where-Object { $_ -match '^MemTotal:\s+(\d+) kB' } | Select-Object -First 1
			if ($line -match '(\d+) kB') { $memoryGB = [double]$Matches[1] / 1MB }
			foreach ($vram in Get-ChildItem /sys/class/drm/card*/device/mem_info_vram_total -ErrorAction SilentlyContinue)
			{
				$gpuMemoryGB = [Math]::Max($gpuMemoryGB, [double](Get-Content $vram) / 1GB)
			}
			if ($gpuMemoryGB -eq 0 -and (Get-Command nvidia-smi -ErrorAction SilentlyContinue))
			{
				$mib = & nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>$null | Select-Object -First 1
				if ($mib) { $gpuMemoryGB = [double]$mib / 1KB }
			}
		}
	}
	catch
	{
		[Console]::Error.WriteLine("assettest: couldn't read the machine's memory ($($_.Exception.Message)): the cores' bound alone")
	}

	$byCores = [Math]::Floor($cores / $kCoresPerClient)
	$bounds = [ordered]@{ "$cores logical cores" = $byCores }
	if ($memoryGB -gt 0)
	{
		$bounds[('{0:F0} GB of memory' -f $memoryGB)] = [Math]::Floor(($memoryGB - $kMemoryReserveGB) / $kMemoryPerClientGB)
	}
	if ($gpuMemoryGB -gt 0)
	{
		$bounds[('{0:F0} GB of gpu memory' -f $gpuMemoryGB)] = [Math]::Floor(($gpuMemoryGB - $kGpuMemoryReserveGB) / $kGpuMemoryPerClientGB)
	}
	$jobs = [int][Math]::Min(16, [Math]::Max(1, ($bounds.Values | Measure-Object -Minimum).Minimum))
	$reasons = ($bounds.GetEnumerator() | ForEach-Object { "$($_.Key): $($_.Value)" }) -join ', '
	return @($jobs, $reasons)
}
if ($Jobs -le 0)
{
	$Jobs, $jobsReasons = Get-ClientJobs
	if ($Client -or $ClientOnly)
	{
		[Console]::Error.WriteLine("assettest: $Jobs clients at once (the least of $jobsReasons; -Jobs <n> to choose)")
	}
}
$Jobs = [Math]::Max(1, $Jobs)

if ((-not $Inputs -or $Inputs.Count -eq 0) -and -not $Presentation)
{
	[Console]::Error.WriteLine('usage: scripts/assettest.ps1 [-Client | -ClientOnly] [-Presentation | -Headless] [-Preset <name>] [-Work <dir>] [-Jobs <n>] <zip, panorama or directory>...')
	exit 2
}

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$exe = if ($IsWindows) { '.exe' } else { '' }

# sorted by their bytes, as the shell's tools did, rather than by culture
function Sort-Ordinal([string[]] $Values)
{
	$sorted = [string[]]@($Values)
	[Array]::Sort($sorted, [StringComparer]::Ordinal)
	return , $sorted
}

if (-not $Preset)
{
	# the first configured release preset, else any
	$presets = @(Get-ChildItem -Path (Join-Path $root 'build') -Directory -ErrorAction SilentlyContinue | ForEach-Object Name)
	$presets = Sort-Ordinal $presets
	$Preset = ($presets | Where-Object { $_ -like '*-release' } | Select-Object -First 1)
	if (-not $Preset)
	{
		$Preset = $presets | Select-Object -First 1
	}
}
$build = Join-Path $root "build/$Preset"
$assettest = Join-Path $build "assettest$exe"
if (-not (Test-Path -LiteralPath $assettest -PathType Leaf))
{
	[Console]::Error.WriteLine("no assettest in ${build}: build preset '$Preset' first")
	exit 2
}

# the vcpkg install tree for the preset's triplet (the preset name without its config)
$config = $Preset.Substring($Preset.LastIndexOf('-') + 1)
$triplet = $Preset.Substring(0, $Preset.LastIndexOf('-'))
$installDir = Join-Path $root "install/$triplet"
$lib = Join-Path $installDir ($(if ($config -eq 'debug') { 'debug/' } else { '' }) + $(if ($IsWindows) { 'bin' } else { 'lib' }))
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
# the validation layer's manifest (debug clients require the layer): on Windows next to its dll, with the other dlls
# (the vulkan-validationlayers port's layer_path), elsewhere in share/vulkan/explicit_layer.d
if (-not $env:VK_LAYER_PATH)
{
	$env:VK_LAYER_PATH = if ($IsWindows) { $lib } else { Join-Path $installDir 'share/vulkan/explicit_layer.d' }
}
# -Validate: the layer loaded through the environment, with the settings a debug client gives it in code (see
# src/rhi/vulkan/instance.cpp), unless set; each client's messages to a file of its own (see Start-ClientRun). a debug
# client loads it itself
$validating = $Validate -and $config -ne 'debug'
if ($Validate -and -not $validating)
{
	[Console]::Error.WriteLine("-Validate: a debug preset's clients load the validation layer themselves")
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
# the graphics apis the client runs are made on: every one the platform's client has (vulkan, and metal on macOS, d3d12 on
# Windows), or SPEEDO_GRAPHICS_API's alone where it is set; -Validate with the clients on Metal sets its api validation,
# on D3D12 its debug layer, each api's runs alone (see Start-ClientRun), any preset's, unless set
if (-not $GraphicsApi -or $GraphicsApi.Count -eq 0)
{
	$GraphicsApi = if ($env:SPEEDO_GRAPHICS_API) { @($env:SPEEDO_GRAPHICS_API) }
		elseif ($IsWindows) { @('vulkan', 'd3d12') }
		elseif ($IsMacOS) { @('vulkan', 'metal') }
		else { @('vulkan') }
}
$GraphicsApi = @($GraphicsApi | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$apiValidation = @{}
if ($Validate -and -not $env:MTL_DEBUG_LAYER) { $apiValidation['metal'] = @{ MTL_DEBUG_LAYER = '1' } }
if ($Validate -and -not $env:SPEEDO_D3D12_VALIDATION) { $apiValidation['d3d12'] = @{ SPEEDO_D3D12_VALIDATION = '1' } }
# the vulkan driver, unless one is chosen: on macOS the mesa port's KosmicKrisp, a host dependency, so in the host
# triplet's install tree
if ($IsMacOS -and -not $env:VK_DRIVER_FILES -and -not $env:VK_ICD_FILENAMES)
{
	$icd = Get-ChildItem -Path (Join-Path $root 'install/*/share/vulkan/icd.d/kosmickrisp_mesa_icd.*.json') -ErrorAction SilentlyContinue | Select-Object -First 1
	if ($icd) { $env:VK_DRIVER_FILES = $icd.FullName }
}
# KosmicKrisp's ray queries, which the client asks for only with SPEEDO_RAY_QUERY=1 (opt in on macOS since 2026-11-08,
# see RayQueriesEnabled) unless MESA_KK_EXPERIMENTAL is set without them: several clients tracing at once made the gpu
# restart ("CDM Kill timeout"), clients stuck exiting and the machine panic, where one at a time rarely does
$kosmicKrisp = "$env:VK_DRIVER_FILES$env:VK_ICD_FILENAMES" -match 'kosmickrisp'
$rayQueries = $kosmicKrisp -and $env:SPEEDO_RAY_QUERY -eq '1' -and
	($null -eq $env:MESA_KK_EXPERIMENTAL -or $env:MESA_KK_EXPERIMENTAL -match 'ray_query|all')
# and the Metal backend's, whose ray tracing restarts the gpu as well (see docs/notes/indirect-lighting.md)
$rayQueries = $rayQueries -or ($IsMacOS -and $env:SPEEDO_RAY_QUERY -eq '1' -and $GraphicsApi -contains 'metal')
if ($rayQueries -and $Jobs -gt 1)
{
	[Console]::Error.WriteLine("Ray queries on macOS (SPEEDO_RAY_QUERY=1): running the clients one at a time (-Jobs $Jobs asked for)")
	$Jobs = 1
}
# a sanitize or tsan preset's reports: with stacks, symbolized by the host llvm's llvm-symbolizer. tsan reports and goes
# on, exiting with 66 at the end: the client runs fail on the reports below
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
	# the Vulkan loader's drivers kept loaded to the end (the loader's switch for sanitizers): unloaded, what a driver's
	# globals held (its static initializers', lavapipe's) is a leak to LeakSanitizer, and its frames unnamed
	if (-not $env:VK_LOADER_DISABLE_DYNAMIC_LIBRARY_UNLOADING) { $env:VK_LOADER_DISABLE_DYNAMIC_LIBRARY_UNLOADING = '1' }
}

if (-not $Work)
{
	$Work = Join-Path ([IO.Path]::GetTempPath()) ("assettest." + [IO.Path]::GetRandomFileName())
}
# the logs per preset (logs/<preset>), so that a later run of another preset (debug after profile) keeps them
$logs = Join-Path $Work "logs/$Preset"
New-Item -ItemType Directory -Force -Path (Join-Path $Work 'assets'), $logs | Out-Null
$Work = (Resolve-Path $Work).Path
Write-Output "work dir: $Work"

Add-Type -AssemblyName System.IO.Compression.FileSystem

# the model files under a directory, without macOS resource forks
function Get-Models([string] $Directory, [switch] $Shallow)
{
	$files = if ($Shallow) { Get-ChildItem -LiteralPath $Directory -File } else { Get-ChildItem -LiteralPath $Directory -File -Recurse }
	$files | Where-Object {
		$_.Extension -in '.obj', '.gltf', '.glb' -and -not $_.Name.StartsWith('._') -and
		$_.FullName -notmatch '[\\/]__MACOSX[\\/]'
	} | ForEach-Object FullName
}

# the first image (png, jpg, jpeg or tga) under a directory
function Get-FirstImage([string] $Directory, [switch] $Shallow)
{
	$files = if ($Shallow) { Get-ChildItem -LiteralPath $Directory -File } else { Get-ChildItem -LiteralPath $Directory -File -Recurse }
	$images = @($files | Where-Object { $_.Extension -in '.png', '.jpg', '.jpeg', '.tga' -and -not $_.Name.StartsWith('._') } |
		ForEach-Object FullName)
	(Sort-Ordinal $images) | Select-Object -First 1
}

$dirs = [System.Collections.Generic.List[string]]::new()
$setArchives = [System.Collections.Generic.List[string]]::new() # zip archives of several models (sets of variants), which the client loads as one, side by side
$setFolders = [System.Collections.Generic.List[string]]::new() # the same for the subdirectories of a directory, e.g. a gltf sample model's encodings
$environmentFiles = [System.Collections.Generic.List[string]]::new() # panoramas given on their own
foreach ($item in $Inputs)
{
	if (Test-Path -LiteralPath $item -PathType Container)
	{
		$dir = (Get-Item -LiteralPath $item).ResolvedTarget
		if (-not $dir) { $dir = (Resolve-Path -LiteralPath $item).Path }
		$dirs.Add($dir)
		# a directory of a model's encodings given directly (a gltf sample model: its files, in subdirectories, all named
		# after it): one run, as when its parent is given
		$encodings = @(Get-Models $dir)
		$name = Split-Path $dir -Leaf
		if (@(Get-Models $dir -Shallow).Count -eq 0 -and $encodings.Count -gt 1 -and
			@($encodings | Where-Object { [IO.Path]::GetFileNameWithoutExtension($_) -ne $name }).Count -eq 0)
		{
			$setFolders.Add($dir)
			continue
		}
		foreach ($sub in Get-ChildItem -LiteralPath $dir -Directory)
		{
			if (@(Get-Models $sub.FullName).Count -gt 1)
			{
				$setFolders.Add($sub.FullName)
			}
		}
	}
	elseif ($item -like '*.hdr' -and (Test-Path -LiteralPath $item -PathType Leaf))
	{
		$environmentFiles.Add((Resolve-Path -LiteralPath $item).Path)
	}
	elseif ($item -like '*.zip' -and (Test-Path -LiteralPath $item -PathType Leaf))
	{
		$name = [IO.Path]::GetFileNameWithoutExtension($item)
		$extracted = Join-Path $Work "assets/$name"
		if (-not (Test-Path -LiteralPath $extracted))
		{
			Write-Output "extracting $item"
			New-Item -ItemType Directory -Force -Path $extracted | Out-Null
			try
			{
				[System.IO.Compression.ZipFile]::ExtractToDirectory((Resolve-Path -LiteralPath $item).Path, $extracted, $true)
			}
			catch
			{
				[Console]::Error.WriteLine("failed to extract ${item}: $($_.Exception.Message)")
				exit 1
			}
		}
		$dirs.Add($extracted)
		if (@(Get-Models $extracted).Count -gt 1)
		{
			$setArchives.Add((Resolve-Path -LiteralPath $item).Path)
		}
	}
	else
	{
		[Console]::Error.WriteLine("not a zip archive, panorama (.hdr) or directory: $item")
		exit 2
	}
}

$failed = $false

if ($check)
{
	# stderr too: a sanitizer's reports go there
	& $assettest @dirs @environmentFiles 2>&1 | ForEach-Object { "$_" } | Tee-Object -FilePath (Join-Path $logs 'assettest.log')
	if ($LASTEXITCODE -ne 0)
	{
		$failed = $true
	}
}

if ($Client)
{
	$clientExe = Join-Path $build "client$exe"
	if (-not (Test-Path -LiteralPath $clientExe -PathType Leaf))
	{
		[Console]::Error.WriteLine("no client in $build")
		exit 2
	}

	# the client exits this many frames after its loads have finished
	if (-not $env:SPEEDO_AUTOLOAD_EXIT)
	{
		$env:SPEEDO_AUTOLOAD_EXIT = '30'
	}
	# -Captures: the runs' last frames, pinned as scripts/visualtest.ps1 pins its runs (where a variable isn't set), at a size
	# of their own and without the ui, for scripts/quickcompare.ps1 (see Start-ClientRun)
	if ($Captures)
	{
		$Captures = [IO.Path]::GetFullPath($Captures)
		New-Item -ItemType Directory -Force -Path $Captures | Out-Null
		$pinned = [ordered]@{
			SPEEDO_REPEATABLE = '1'; SPEEDO_UI = '0'; SPEEDO_WINDOW_SIZE = $CaptureSize
			SPEEDO_AUTO_EXPOSURE = '0'; SPEEDO_EXPOSURE = '0'; SPEEDO_TIME_FRAME_SECONDS = '0.0166667'
			# (the animations paused half a second in: playing, from a restart at the count's start and a fixed step a
			# frame, CesiumMan's walk was at another place in its stride now and then, a difference in every A/B run)
			SPEEDO_ANIMATION_TIME = '0.5'
			SPEEDO_YEAR = '2026'; SPEEDO_DAY_OF_YEAR = '172'; SPEEDO_TIME_OF_DAY = '10:30'; SPEEDO_LATITUDE = '57.7'
			SPEEDO_GRAIN = '0'; SPEEDO_MOTION_BLUR = '0'; SPEEDO_LENS_GLARE = '0'
		}
		foreach ($name in $pinned.Keys)
		{
			if (-not [Environment]::GetEnvironmentVariable($name)) { [Environment]::SetEnvironmentVariable($name, $pinned[$name]) }
		}
	}
	# its windows open behind the others, without taking the focus (the runs would interrupt whoever is working)
	if (-not $env:SPEEDO_BACKGROUND)
	{
		$env:SPEEDO_BACKGROUND = '1'
	}
	# fifo: with mailbox, nvidia's windows driver hangs about 1 exit in 100 in vkDestroySwapchainKHR (0 in 858 with fifo)
	if (-not $env:SPEEDO_PRESENT_MODE)
	{
		$env:SPEEDO_PRESENT_MODE = 'fifo'
	}
	# a model's material variants all laid out, a copy of it for each (each file's, of a set: see SPEEDO_AUTOLOAD_VARIANTS)
	if (-not $env:SPEEDO_AUTOLOAD_VARIANTS)
	{
		$env:SPEEDO_AUTOLOAD_VARIANTS = 'all'
	}
	$timeout = if ($env:ASSETTEST_CLIENT_TIMEOUT) { [int]$env:ASSETTEST_CLIENT_TIMEOUT } else { 600 }
	$caffeinate = if ($IsMacOS) { Get-Command caffeinate -ErrorAction SilentlyContinue } else { $null }

	$script:pass = 0
	$script:fail = 0
	# whether a client didn't end when killed (see Complete-ClientRun): the gpu wedged, and no client runs after it
	$script:wedged = $false

	# the client runs, queued by Add-ClientRun and run by Invoke-ClientRuns: $Jobs at once, each worker with a user profile
	# of its own (<work>/user-<n>: clients write their pipeline cache, shader intermediates and asset caches there), a
	# run going to the same worker (by a hash of its label), whose caches stay warm from one test to the next, unless
	# another worker with none of its own left takes it (see Invoke-ClientRuns)
	$script:runs = [System.Collections.Generic.List[object]]::new()

	# queues a client run on a model (a file, or a zip archive), drawn with image on the default material if given, and lit
	# by an environment panorama if given (else the procedural sky), with variables of its own (split screen's, see below)
	function Add-ClientRun([string] $Model, [string] $Image, [string] $Label, [string] $Environment = '', [string] $PresentationTest = '', [hashtable] $Variables = @{}, [string] $Api = '')
	{
		# FNV-1a, stable across runs (string hash codes are randomized per process)
		[uint32] $hash = 2166136261
		foreach ($byte in [Text.Encoding]::UTF8.GetBytes($Label))
		{
			$hash = [uint32](([uint64]($hash -bxor $byte) * 16777619) % 4294967296)
		}
		$script:runs.Add([pscustomobject]@{
			Model = $Model; Image = $Image; Label = $Label; Environment = $Environment; PresentationTest = $PresentationTest; Variables = $Variables
			Api = $Api; Worker = [int]($hash % [uint32]$Jobs) + 1
			Process = $null; Start = $null; Log = (Join-Path $logs "client-$Label.log"); Done = $false; Lines = @()
			Estimate = 0.0; Seconds = 0; TimedOut = $false
		})
	}

	function Start-ClientRun($Run)
	{
		$Run.Start = Get-Date
		$env:SPEEDO_AUTOLOAD_MODEL = $Run.Model
		$env:SPEEDO_AUTOLOAD_IMAGE = $Run.Image
		$env:SPEEDO_AUTOLOAD_ENVIRONMENT = $Run.Environment
		# a presentation test (see -Presentation) in the foreground: windows minimizes and throttles background windows
		$background = $env:SPEEDO_BACKGROUND
		if ($Run.PresentationTest)
		{
			$env:SPEEDO_PRESENTATION_TEST = $Run.PresentationTest
			$env:SPEEDO_BACKGROUND = '0'
		}
		# its graphics api, and that api's validation (-Validate), as its own variables; and with -Captures, its last frame's
		# file (the presentation tests' frames aren't the same twice)
		$variables = @{} + $Run.Variables
		if ($Captures -and -not $Run.PresentationTest)
		{
			$variables['SPEEDO_CAPTURE'] = Join-Path $Captures "$($Run.Label).bmp"
		}
		if ($Run.Api)
		{
			$variables['SPEEDO_GRAPHICS_API'] = $Run.Api
			if ($apiValidation.ContainsKey($Run.Api))
			{
				foreach ($name in $apiValidation[$Run.Api].Keys) { $variables[$name] = $apiValidation[$Run.Api][$name] }
			}
		}
		foreach ($name in $variables.Keys)
		{
			[Environment]::SetEnvironmentVariable($name, $variables[$name])
		}
		# -Validate: the layer's messages, appended to the log once the client is done (see Complete-ClientRun)
		if ($validating)
		{
			Remove-Item -LiteralPath "$($Run.Log).validation" -ErrorAction SilentlyContinue
			$env:VK_KHRONOS_VALIDATION_LOG_FILENAME = "$($Run.Log).validation"
		}
		try
		{
			# worker 0: the warm-up's, the profile the workers' start from (see Invoke-ClientRuns)
			$user = Join-Path $Work $(if ($Run.Worker -gt 0) { "user-$($Run.Worker)" } else { 'user' })
			$Run.Process = Start-Process -FilePath $clientExe -ArgumentList '-u', "`"$user`"" -PassThru -NoNewWindow `
				-RedirectStandardOutput $Run.Log -RedirectStandardError "$($Run.Log).stderr"
		}
		finally
		{
			Remove-Item Env:SPEEDO_AUTOLOAD_MODEL, Env:SPEEDO_AUTOLOAD_IMAGE, Env:SPEEDO_AUTOLOAD_ENVIRONMENT, Env:SPEEDO_PRESENTATION_TEST, Env:VK_KHRONOS_VALIDATION_LOG_FILENAME -ErrorAction SilentlyContinue
			# (the variable an api run set back as it was: SPEEDO_GRAPHICS_API's own, where it was set)
			foreach ($name in $variables.Keys)
			{
				[Environment]::SetEnvironmentVariable($name, $null)
			}
			if ($variables.ContainsKey('SPEEDO_GRAPHICS_API') -and $script:graphicsApiVariable) { $env:SPEEDO_GRAPHICS_API = $script:graphicsApiVariable }
			$env:SPEEDO_BACKGROUND = $background
		}
		$null = $Run.Process.Handle # keeps the exit code available after the process exits (windows)
	}

	# collects a finished (or timed out) run's result into its lines
	function Complete-ClientRun($Run, [bool] $TimedOut)
	{
		# (one that doesn't end when killed: the gpu is wedged, and the run stops, see Invoke-ClientRuns)
		$stuck = $TimedOut -and -not (Stop-Client $Run.Process)
		if ($stuck)
		{
			Write-GpuWedged $Run.Process $Run.Log
			$script:wedged = $true
		}
		# one log: what the client printed to stdout, then to stderr, then the validation layer's messages (-Validate)
		$log = $Run.Log
		foreach ($part in "$log.stderr", "$log.validation")
		{
			if (Test-Path -LiteralPath $part)
			{
				Get-Content -LiteralPath $part | Add-Content -LiteralPath $log
				# on windows a client started meanwhile may hold it open (Start-Process's redirects are inherited by the
				# processes started while they are open), which stopped the whole run: it is complete, and the next run of
				# this model overwrites it
				Remove-Item -LiteralPath $part -ErrorAction SilentlyContinue
			}
		}
		if ($TimedOut)
		{
			Add-Content -LiteralPath $log "timed out after ${timeout}s$(if ($stuck) { ", and didn't end when killed (the gpu wedged)" })"
		}
		$status = if ($stuck) { 'none: still running' } else { $Run.Process.ExitCode }
		$seconds = [int]((Get-Date) - $Run.Start).TotalSeconds
		$Run.Seconds = $seconds
		$Run.TimedOut = $TimedOut
		$name = if ($Run.PresentationTest) { $Run.Label } elseif ($Run.Variables.Count -gt 0) { "$($Run.Model) ($($Run.Label))" } elseif ($Run.Model) { $Run.Model } elseif ($Run.Environment) { $Run.Environment } else { $Run.Label }
		if ($Run.Api -and $GraphicsApi.Count -gt 1) { $name = "$name [$($Run.Api)]" }

		$problems = @(Select-String -LiteralPath $log -Pattern 'Failed to load (model|image|archive|environment)|\(errno: |VUID-|UNASSIGNED-|Validation (Error|Warning): |WARNING-CoreValidation-|timed out after|ERROR: (Address|Thread)Sanitizer|runtime error: |WARNING: ThreadSanitizer|failed assertion `|Metal: command buffer .* failed' |
			ForEach-Object Line | Group-Object | Sort-Object Name | Select-Object -First 5 |
			ForEach-Object { '{0,7} {1}' -f $_.Count, $_.Name })
		if ($status -ne 0 -or $problems.Count -gt 0)
		{
			$Run.Lines = @("FAIL client $name (exit $status, ${seconds}s, log: $log)") + @($problems | ForEach-Object { "    $_" })
			$script:fail++
		}
		else
		{
			$Run.Lines = @("PASS client $name (${seconds}s)")
			$script:pass++
		}
		$Run.Done = $true
	}

	# what each client run took the last time it ran with this preset (label, tab, seconds), by which each worker takes its
	# longest first and an idle worker takes another's shortest
	$durationsFile = Join-Path $logs 'durations.tsv'
	function Read-Durations
	{
		$durations = @{}
		if (Test-Path -LiteralPath $durationsFile)
		{
			foreach ($line in Get-Content -LiteralPath $durationsFile)
			{
				$label, $seconds = $line -split "`t", 2
				if ($label -and $seconds -as [double])
				{
					$durations[$label] = [double]$seconds
				}
			}
		}
		return $durations
	}

	# runs the queued runs, one at a time per worker, and prints their results in the order they were queued. each worker
	# runs its own (by the hash of their labels, whose caches it holds) longest first, by what they took last time (the
	# median of the known for one never run); a worker with none of its own left takes the shortest of the busiest worker's
	# (the most estimated time left), a model it may have no caches of, but which is short: assigned once and for all, as
	# they were, the workers that ran out waited for the one with the most, and the end of a run was one worker's alone.
	# -Alone keeps them to their workers (the presentation tests, all one worker's: each takes over the display)
	function Invoke-ClientRuns([switch] $Alone)
	{
		# wake the display, and keep it awake until the script exits: glfw finds no monitors while it sleeps (on macos), and
		# the clients then fail to start. kept awake per client, as it was, nothing kept it awake between two, and once every
		# client after the first failed so (57 of the quick tier's 58, 2026-11-04, the user away). before the warm-up below,
		# which in a sanitize build outlasts the display's sleep timer (it slept 3 minutes into the first warm-up, whose ui
		# frame's fence then timed out: a hang's crash report). A locked screen turns the display off within seconds whatever
		# caffeinate asks: no client runs until it is unlocked. -Headless clients need no display, but the system kept from
		# idle sleep (-i) all the same: asleep, it stops them, and on waking each one's crash watch reports a hang (the
		# warm-up and the four clients after it lost so, 2026-11-13, the user away: the machine slept 35 s into each, see
		# pmset -g log)
		if ($caffeinate)
		{
			if (-not $Headless)
			{
				& $caffeinate -u -t 1
			}
			if (-not $script:awake)
			{
				$arguments = if ($Headless) { @('-i', '-w', $PID) } else { @('-d', '-i', '-w', $PID) }
				$script:awake = Start-Process -FilePath $caffeinate.Source -ArgumentList $arguments -PassThru
			}
		}

		# a new worker's profile starts as a copy of a warm one, so that its caches are warm: of <work>/user, or else of a
		# worker's that is there (a work dir from before the warm-up, or from fewer -Jobs); on macos a clone (copy-on-write,
		# so it takes no time or space until it changes), elsewhere a copy. where there is none, a client with nothing to
		# load but the sky (the warm-up, a run like the others, one a graphics api) first compiles the shaders and makes
		# the pipelines into <work>/user, once: every worker compiling them at once, four cold compiles side by side took
		# 601 s in a sanitize build, past the clients' timeout (the first of each worker's; one alone took 291 s), and the
		# quick tier's first run on 12 workers 276 s against 88 warm (Windows, profile, 2026-11-15)
		$shared = Join-Path $Work 'user'
		$missing = @(1..$Jobs | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Work "user-$_")) })
		$source = if (Test-Path -LiteralPath $shared) { $shared } else
		{
			Get-ChildItem -LiteralPath $Work -Directory -Filter 'user-*' -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^user-\d+$' } |
				Sort-Object { [int]($_.Name -replace 'user-', '') } | Select-Object -First 1 -ExpandProperty FullName
		}
		if ($Jobs -gt 1 -and $missing.Count -gt 0 -and -not $source)
		{
			foreach ($api in $GraphicsApi)
			{
				$label = if ($GraphicsApi.Count -gt 1) { "warm-up-$api" } else { 'warm-up' }
				$warmup = [pscustomobject]@{
					Model = ''; Image = ''; Label = $label; Environment = ''; PresentationTest = ''; Variables = @{}; Worker = 0
					Api = $api; Process = $null; Start = $null; Log = (Join-Path $logs "client-$label.log"); Done = $false; Lines = @()
					Estimate = 0.0; Seconds = 0; TimedOut = $false
				}
				Start-ClientRun $warmup
				while (-not $warmup.Process.HasExited -and ((Get-Date) - $warmup.Start).TotalSeconds -le $timeout)
				{
					Start-Sleep -Milliseconds 200
				}
				Complete-ClientRun $warmup (-not $warmup.Process.HasExited)
				$warmup.Lines | ForEach-Object { Write-Output $_ }
				if ($script:wedged)
				{
					Write-Output "STOP: the gpu wedged in the warm-up: no client run. reboot, then run again"
					$script:fail += $script:runs.Count
					return
				}
			}
			$source = $shared
		}
		foreach ($worker in $missing)
		{
			$user = Join-Path $Work "user-$worker"
			if ($source -and (Test-Path -LiteralPath $source))
			{
				if ($IsMacOS) { & cp -c -R $source $user }
				else { Copy-Item -LiteralPath $source -Destination $user -Recurse }
			}
		}

		$durations = Read-Durations
		$known = @($durations.Values | Sort-Object)
		$default = if ($known.Count -gt 0) { $known[[int]($known.Count / 2)] } else { 60.0 }
		$queues = @{}
		foreach ($worker in 1..$Jobs)
		{
			$queues[$worker] = [System.Collections.Generic.List[object]]::new()
		}
		foreach ($run in $script:runs)
		{
			$run.Estimate = if ($durations.ContainsKey($run.Label)) { $durations[$run.Label] } else { $default }
			$queues[$run.Worker].Add($run)
		}
		foreach ($worker in 1..$Jobs)
		{
			$sorted = @($queues[$worker] | Sort-Object -Stable -Property @{ Expression = 'Estimate'; Descending = $true })
			$queues[$worker] = [System.Collections.Generic.List[object]]::new()
			foreach ($run in $sorted) { $queues[$worker].Add($run) }
		}
		$running = @{}
		$printed = 0
		while ($printed -lt $script:runs.Count)
		{
			# a client that didn't end when killed (Complete-ClientRun): the gpu is wedged, and every client after would hang
			# as well. the others running stopped (failed), the rest not run (failed too), and what ran printed
			if ($script:wedged)
			{
				foreach ($worker in @($running.Keys))
				{
					Complete-ClientRun $running[$worker] $true
				}
				$running.Clear()
				$notRun = @($script:runs | Where-Object { -not $_.Done })
				foreach ($run in $script:runs | Where-Object Done) { if ($script:runs.IndexOf($run) -ge $printed) { $run.Lines | ForEach-Object { Write-Output $_ } } }
				foreach ($run in $notRun) { Write-Output "FAIL client $($run.Label) (not run: the gpu wedged)" }
				$script:fail += $notRun.Count
				Write-Output "STOP: the gpu wedged: $($notRun.Count) of $($script:runs.Count) client runs not run. reboot, then run again"
				break
			}
			foreach ($worker in 1..$Jobs)
			{
				$run = $running[$worker]
				if ($run -and ($run.Process.HasExited -or ((Get-Date) - $run.Start).TotalSeconds -gt $timeout))
				{
					Complete-ClientRun $run (-not $run.Process.HasExited)
					$running.Remove($worker)
					$run = $null
					if ($script:wedged)
					{
						break
					}
				}
				if ($run)
				{
					continue
				}
				$next = $null
				if ($queues[$worker].Count -gt 0)
				{
					$next = $queues[$worker][0]
					$queues[$worker].RemoveAt(0)
				}
				elseif (-not $Alone)
				{
					$busiest = $null
					$most = 0.0
					foreach ($other in 1..$Jobs)
					{
						$left = ($queues[$other] | Measure-Object -Property Estimate -Sum).Sum
						if ($queues[$other].Count -gt 0 -and $left -gt $most)
						{
							$busiest = $other
							$most = $left
						}
					}
					if ($busiest)
					{
						$last = $queues[$busiest].Count - 1
						$next = $queues[$busiest][$last]
						$queues[$busiest].RemoveAt($last)
						$next.Worker = $worker
					}
				}
				if ($next)
				{
					$running[$worker] = $next
					Start-ClientRun $next
				}
			}
			while ($printed -lt $script:runs.Count -and $script:runs[$printed].Done)
			{
				$script:runs[$printed].Lines | ForEach-Object { Write-Output $_ }
				$printed++
			}
			Start-Sleep -Milliseconds 50
		}

		# what they took, for the next run's order (the runs timed out keep what they took before)
		$durations = Read-Durations
		foreach ($run in $script:runs)
		{
			if (-not $run.TimedOut)
			{
				$durations[$run.Label] = $run.Seconds
			}
		}
		$durations.GetEnumerator() | Sort-Object Key | ForEach-Object { "$($_.Key)`t$($_.Value)" } | Set-Content -LiteralPath $durationsFile
	}

	# an archive of several models is one run, with its first image (its textures can be missing, or its models leave
	# the default material to an image, as sphere.zip's do)
	$setDirs = [System.Collections.Generic.List[string]]::new()
	foreach ($archive in $setArchives)
	{
		$name = [IO.Path]::GetFileNameWithoutExtension($archive)
		$dir = Join-Path $Work "assets/$name"
		$setDirs.Add($dir)
		Add-ClientRun $archive (Get-FirstImage $dir) $name
	}
	# a set's label is its folder's name, with its parent's where another set's folder has the same name (the glTF research
	# scenes' gltf folders: as one label, the runs wrote each other's logs and captures)
	$leafCounts = @{}
	foreach ($folder in $setFolders)
	{
		$leaf = Split-Path $folder -Leaf
		$leafCounts[$leaf] = 1 + [int]$leafCounts[$leaf]
	}
	foreach ($folder in $setFolders)
	{
		$setDirs.Add($folder)
		$leaf = Split-Path $folder -Leaf
		$label = $leafCounts[$leaf] -gt 1 ? "$(Split-Path (Split-Path $folder -Parent) -Leaf)-$leaf" : $leaf
		Add-ClientRun $folder '' ($label -replace ' ', '_')
	}

	$models = Sort-Ordinal @($dirs | ForEach-Object { Get-Models $_ })
	foreach ($model in $models)
	{
		if ($setDirs | Where-Object { $model.StartsWith($_ + [IO.Path]::DirectorySeparatorChar) })
		{
			continue
		}

		# an obj model's textures can be missing, so it is drawn with an image next to it on the default material
		$dir = Split-Path $model
		$image = if ([IO.Path]::GetExtension($model) -eq '.obj') { Get-FirstImage $dir -Shallow } else { '' }
		Add-ClientRun $model $image ("{0}-{1}" -f (Split-Path $dir -Leaf), ((Split-Path $model -Leaf) -replace ' ', '_'))
	}

	# the environment panoramas, each on its own
	$environments = Sort-Ordinal @(@($dirs | ForEach-Object {
		Get-ChildItem -LiteralPath $_ -File -Recurse -Filter '*.hdr' | Where-Object { -not $_.Name.StartsWith('._') } | ForEach-Object FullName }) +
		$environmentFiles)
	foreach ($environment in $environments)
	{
		Add-ClientRun '' '' ("environment-{0}" -f [IO.Path]::GetFileNameWithoutExtension($environment)) $environment
	}

	# split screen: the runs scripts/test-assets/splitscreen.txt names (by label) again, in a 2x2 grid of views turned apart
	# about the model, each view with its own exposure, shadow cascades and indirect lighting clips
	$splitScreenList = Join-Path $root 'scripts/test-assets/splitscreen.txt'
	$splitScreen = if (Test-Path -LiteralPath $splitScreenList) { @(Get-Content -LiteralPath $splitScreenList | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }) } else { @() }
	foreach ($run in @($script:runs | Where-Object { $splitScreen -contains $_.Label }))
	{
		Add-ClientRun $run.Model $run.Image "$($run.Label)-splitscreen" $run.Environment '' @{ SPEEDO_LAYOUT = '2x2'; SPEEDO_CAMERA_VIEWS = 'around' }
	}

	# without ray queries: the runs scripts/test-assets/norayqueries.txt names (by label) again with SPEEDO_RAY_QUERY=0, the
	# shaders' BVHs tracing the rays (HARDWARE_RAY_QUERY 0, as on macOS by default and on devices without ray queries), so that
	# the shaders' other variant compiles and draws before every commit: on 2026-11-23 a shader change used what only the
	# ray queries' variant defines, and the tier, every client of it with ray queries on Windows, passed (the visual checks'
	# ray-queries reference caught it). not where the clients don't take ray queries anyway (macOS without
	# SPEEDO_RAY_QUERY=1: the same runs again)
	if (-not $IsMacOS -or $env:SPEEDO_RAY_QUERY -eq '1')
	{
		$noRayQueriesList = Join-Path $root 'scripts/test-assets/norayqueries.txt'
		$noRayQueries = if (Test-Path -LiteralPath $noRayQueriesList) { @(Get-Content -LiteralPath $noRayQueriesList | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }) } else { @() }
		foreach ($run in @($script:runs | Where-Object { $noRayQueries -contains $_.Label }))
		{
			Add-ClientRun $run.Model $run.Image "$($run.Label)-norayqueries" $run.Environment '' @{ SPEEDO_RAY_QUERY = '0' }
		}
	}

	# each run once per graphics api (see -GraphicsApi): Vulkan's labels as they were (the durations kept by label), the
	# others' suffixed by their api
	$script:graphicsApiVariable = $env:SPEEDO_GRAPHICS_API
	$baseRuns = @($script:runs)
	$script:runs.Clear()
	foreach ($api in $GraphicsApi)
	{
		foreach ($run in $baseRuns)
		{
			$label = if ($api -eq 'vulkan') { $run.Label } else { "$($run.Label)-$api" }
			Add-ClientRun $run.Model $run.Image $label $run.Environment $run.PresentationTest $run.Variables $api
		}
	}
	# a label is a run's log and capture: two runs of one wrote each other's
	$duplicates = @($script:runs | Group-Object Label | Where-Object Count -GT 1 | ForEach-Object Name)
	if ($duplicates.Count -gt 0)
	{
		[Console]::Error.WriteLine("client runs with the same label (their logs and captures would overwrite each other): $($duplicates -join ', ')")
		exit 2
	}

	# the gpu's lock (macOS: see gpu.ps1), alone where the clients take ray queries, held to the end
	Enter-GpuLock 'assettest' (Test-GpuAlone)
	Invoke-ClientRuns

	# the presentation tests, alone (each takes over the display): View > Presentation's options and the fullscreen
	# switches, in and out of each fullscreen mode under each present mode, with image counts and resizes between, on the
	# primary monitor, then the second (a step to a monitor there isn't does nothing). not after the gpu wedged
	if ($Presentation -and -not $script:wedged)
	{
		$sequence = 'fullscreen;fullscreen;fullscreen=borderless;fullscreen;fullscreen;present=immediate;fullscreen;present=fifo;' +
			'images=4;fullscreen;fullscreen=exclusive;fullscreen;present=mailbox;fullscreen;present=immediate;fullscreen;fullscreen;' +
			'size=1600x900;images=3;fullscreen;fullscreen;present=fifo_relaxed;fullscreen;images=2;fullscreen;present=fifo;' +
			'size=900x700;fullscreen;fullscreen'
		$script:runs.Clear()
		foreach ($api in $GraphicsApi)
		{
			foreach ($monitor in 0, 1)
			{
				$label = if ($api -eq 'vulkan') { "presentation-monitor$monitor" } else { "presentation-monitor$monitor-$api" }
				Add-ClientRun '' '' $label '' "monitor=$monitor;$sequence" @{} $api
			}
		}
		foreach ($run in $script:runs)
		{
			$run.Worker = 1
		}
		Invoke-ClientRuns -Alone
	}

	Write-Output "client: $script:pass pass, $script:fail fail."
	if ($script:fail -gt 0)
	{
		$failed = $true
	}
}

exit [int]$failed
