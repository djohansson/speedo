<#
.SYNOPSIS
Which frame graph passes gain from running on the compute queue, beside the graphics queue's work
(docs/backends-plan.md, "Async compute"): the frame time with each of a list of pass sets on it, against the renderer's
default set.

.DESCRIPTION
Runs the client (build/<preset>/client) at each scene's pose (-Scenes: bistro, sponza), headless, at -Size framebuffer
pixels, once for each set of passes (SPEEDO_ASYNC_COMPUTE), one client at a time, the sets one after the other and
that -Rounds times over, so that a drift of the machine's shows as a difference between the rounds rather than between
the sets. A run of 300 frames first, not counted, warms the scene's caches and pipelines.

The sets (-Sets names them; without it, all):

  default        the renderer's (the variable unset: the GI pass and the traced shadows' chain on Apple's gpus,
                 Clouds and Clouds Resolve on the others')
  none           nothing on the compute queue
  clouds         the clouds' march and resolve (the default on PC)
  gi             the GI pass
  gi+sky         and the aerial perspective and the clouds
  gi+shadow      and the traced shadows' chain (classify, trace, denoise)
  gi+emitters    and the emitters' chain
  gi+near        and the near field's chain
  gi+reflections and the reflections' chain
  gi+post        and the upscaler's passes, the lens, bloom and sharpening
  gi+traces      and the three trace kernels alone, without their filters
  gi+chains      and the shadows', emitters', near field's and reflections' chains
  gi+all         and all of the above
  chains         the four chains without the GI pass

-Custom adds sets of its own: 'name=Pass A;Pass B' (exact pass names, compute passes only: a pass with attachments
named fails the run, which the table says).

The measure is the frame time (the median of the draw thread's half seconds once the lighting has warmed up), beside
the gpu's Frame scope and the passes the compute queue timed, as the client lists them: none listed for a set that
names passes means the device runs no compute queue beside its graphics queue (KosmicKrisp has one queue; D3D12 keeps
a frame whose shaders traverse the BVHs on the graphics queue, so its runs want hardware ray queries).

Bistro is measured at the pose and settings of the 30 Hz measurements (SPEEDO_QUALITY=device, the fog, the exposure
pinned), both scenes with the surface cache taken for settled from its 257th update
(SPEEDO_GI_CACHE_SETTLED_FRAMES), which is what a long session costs. Variables set outside pass through to the
clients (SPEEDO_RAY_QUERY, SPEEDO_REORDER_PASSES, a Vulkan driver's).

Before each run it waits until no other client runs on the machine: a timing beside another client measures both.
Logs go to -Work (default a new temporary directory), the tables are printed and written to <work>/async.md. The
clients share -User (default temp/user), whose import caches spare each run the import.

.EXAMPLE
scripts/asynccompute.ps1 -Preset x64-windows-clang-profile -Api d3d12 -Scenes bistro

.EXAMPLE
scripts/asynccompute.ps1 -Preset arm64-osx-clang-profile -Sets default,none,gi+near -Custom 'gi+visibility=GI;Main Visibility'
#>
[CmdletBinding(PositionalBinding = $false)]
param(
	[string] $Preset,
	[ValidateSet('', 'vulkan', 'metal', 'd3d12')] [string] $Api = '',
	[string[]] $Scenes = @('bistro', 'sponza'),
	[string[]] $Sets = @(),
	[string[]] $Custom = @(),
	[int] $Frames = 1200,
	[int] $Rounds = 2,
	[string] $Size = '2560x1440',
	[string] $User,
	[string] $Work
)

$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
. (Join-Path $PSScriptRoot 'gpu.ps1')
$exe = if ($IsWindows) { '.exe' } else { '' }

if (-not $Preset)
{
	# the first configured profile preset (its gpu timings), else any
	$presets = @(Get-ChildItem -Path (Join-Path $root 'build') -Directory -ErrorAction SilentlyContinue | ForEach-Object Name | Sort-Object)
	$Preset = ($presets | Where-Object { $_ -like '*-profile' } | Select-Object -First 1)
	if (-not $Preset) { $Preset = $presets | Select-Object -First 1 }
}
$build = Join-Path $root "build/$Preset"
$client = Join-Path $build "client$exe"
if (-not (Test-Path -LiteralPath $client -PathType Leaf))
{
	[Console]::Error.WriteLine("no client in ${build}: build preset '$Preset' first")
	exit 2
}

# the vcpkg install tree's libraries for the preset's triplet (as scripts/assettest.ps1 finds them)
$config = $Preset.Substring($Preset.LastIndexOf('-') + 1)
$triplet = $Preset.Substring(0, $Preset.LastIndexOf('-'))
$lib = Join-Path $root ("install/$triplet/" + $(if ($config -eq 'debug') { 'debug/' } else { '' }) + $(if ($IsWindows) { 'bin' } else { 'lib' }))
$separator = [IO.Path]::PathSeparator
if ($IsMacOS) { $env:DYLD_LIBRARY_PATH = if ($env:DYLD_LIBRARY_PATH) { "$lib$separator$env:DYLD_LIBRARY_PATH" } else { $lib } }
elseif ($IsLinux) { $env:LD_LIBRARY_PATH = if ($env:LD_LIBRARY_PATH) { "$lib$separator$env:LD_LIBRARY_PATH" } else { $lib } }
else { $env:PATH = "$lib$separator$env:PATH" }
# the vulkan driver, unless one is chosen: on macOS the mesa port's KosmicKrisp (a host dependency, as
# scripts/assettest.ps1 finds it)
if ($IsMacOS -and $Api -eq 'vulkan' -and -not $env:VK_DRIVER_FILES -and -not $env:VK_ICD_FILENAMES)
{
	$icd = Get-ChildItem -Path (Join-Path $root 'install/*/share/vulkan/icd.d/kosmickrisp_mesa_icd.*.json') -ErrorAction SilentlyContinue | Select-Object -First 1
	if ($icd) { $env:VK_DRIVER_FILES = $icd.FullName }
}
# the clients' profiles share one shader cache, the checkout's default profile's (as scripts/assettest.ps1's do)
if (-not $env:SPEEDO_SHADER_CACHE) { $env:SPEEDO_SHADER_CACHE = Join-Path $root '.speedo/shader-cache' }

if (-not $User) { $User = Join-Path $root 'temp/user' }
if (-not $Work) { $Work = Join-Path ([IO.Path]::GetTempPath()) "speedo-asynccompute-$(Get-Date -Format 'yyyyMMdd-HHmmss')" }
$null = New-Item -ItemType Directory -Force -Path $Work
$report = Join-Path $Work 'async.md'

# the sets: a name, and SPEEDO_ASYNC_COMPUTE's value ($null: unset, the renderer's own set; ';': set and naming none,
# since an empty variable can't be set on Windows)
$shadow = 'Shadow Classify;Shadow Trace;Shadow Denoise X;Shadow Denoise Y'
$emitters = 'Emitter Sample;Emitter Shade;Emitter New;Emitter X;Emitter Y;Emitter Temporal'
$near = 'GI Near;GI Near X;GI Near Y;GI Near Temporal'
$reflections = 'Reflection Trace;Reflection X;Reflection Y;Reflection Temporal'
$sky = 'Aerial Perspective;Clouds;Clouds Resolve'
$post = 'Upscale Prepare Inputs;Upscale Shading Change Pyramid;Upscale Shading Change;Upscale Prepare Reactivity;Upscale Luma Instability;Upscale Accumulate;Lens;Bloom;Sharpen'
$setTable = @(
	@{ Name = 'default'; Value = $null }
	@{ Name = 'none'; Value = ';' }
	@{ Name = 'clouds'; Value = 'Clouds;Clouds Resolve' }
	@{ Name = 'gi'; Value = 'GI' }
	@{ Name = 'gi+sky'; Value = "GI;$sky" }
	@{ Name = 'gi+shadow'; Value = "GI;$shadow" }
	@{ Name = 'gi+emitters'; Value = "GI;$emitters" }
	@{ Name = 'gi+near'; Value = "GI;$near" }
	@{ Name = 'gi+reflections'; Value = "GI;$reflections" }
	@{ Name = 'gi+post'; Value = "GI;$post" }
	@{ Name = 'gi+traces'; Value = 'GI;Shadow Trace;GI Near;Reflection Trace' }
	@{ Name = 'gi+chains'; Value = "GI;$shadow;$emitters;$near;$reflections" }
	@{ Name = 'gi+all'; Value = "GI;$sky;$shadow;$emitters;$near;$reflections;$post" }
	@{ Name = 'chains'; Value = "$shadow;$emitters;$near;$reflections" }
)
if ($Sets.Count -gt 0)
{
	$unknown = @($Sets | Where-Object { $_ -notin $setTable.Name })
	if ($unknown.Count -gt 0)
	{
		[Console]::Error.WriteLine("unknown set(s) '$($unknown -join "', '")' ($($setTable.Name -join ', '))")
		exit 2
	}
	$setTable = @($setTable | Where-Object { $_.Name -in $Sets })
}
foreach ($entry in $Custom)
{
	$name, $value = $entry -split '=', 2
	if (-not $name -or -not $value)
	{
		[Console]::Error.WriteLine("-Custom '$entry': expected 'name=Pass A;Pass B'")
		exit 2
	}
	$setTable += @{ Name = $name.Trim(); Value = $value.Trim() }
}

# the scenes: Bistro at the pose and settings of the 30 Hz measurements, Sponza at its benchmark pose
$sceneTable = @{
	bistro = @{
		Model = Join-Path $root 'resources/test-assets/mcguire/bistro/Exterior/exterior.obj'
		Variables = @{
			SPEEDO_CAMERA = '-1122.2737,425.1437,158.7027,6.360,77.584'; SPEEDO_TIME_OF_DAY = '10.500'; SPEEDO_TIME_SPEED = '0'; SPEEDO_UNITS = 'cm'
			SPEEDO_FOG_VISIBILITY = '1'; SPEEDO_QUALITY = 'device'; SPEEDO_AUTO_EXPOSURE = '0'; SPEEDO_EXPOSURE = '2.57'
		}
	}
	sponza = @{
		Model = Join-Path $root 'resources/test-assets/glTF-Sample-Assets/Models/Sponza/glTF/Sponza.gltf'
		Variables = @{ SPEEDO_CAMERA = '-8.6117,0.7801,3.0412,0.609,-269.373'; SPEEDO_TIME_OF_DAY = '10.500'; SPEEDO_TIME_SPEED = '0' }
	}
}

$timeout = 1800

# waits until no client runs on the machine (another checkout's or session's too), saying so once
function Wait-Alone
{
	$said = $false
	$quietSeconds = 0
	while ($quietSeconds -lt 6)
	{
		if (@(Get-Process -Name client -ErrorAction SilentlyContinue).Count -gt 0)
		{
			if (-not $said) { Write-Host "  (waiting for another client to end, $(Get-Date -Format 'HH:mm:ss'))" }
			$said = $true
			$quietSeconds = 0
			Start-Sleep -Seconds 10
		}
		else
		{
			$quietSeconds += 3
			Start-Sleep -Seconds 3
		}
	}
}

# sets a variable for the clients, or with $null takes it out: .NET's setter given PowerShell's $null (an empty string to
# it) leaves the variable set and empty where the system has such (not Windows), which SPEEDO_ASYNC_COMPUTE reads as no
# pass at all
function Set-ClientVariable([string] $Name, $Value)
{
	if ($null -eq $Value -or $Value -eq '') { Remove-Item -LiteralPath "Env:$Name" -ErrorAction SilentlyContinue }
	else { [Environment]::SetEnvironmentVariable($Name, $Value) }
}

# runs the client at a scene with a set's value for -Count frames, its log at $Log; returns what it printed of its timings
function Invoke-Client([hashtable] $Scene, $Value, [int] $Count, [string] $Log)
{
	Wait-Alone
	$all = @{
		SPEEDO_HEADLESS = '1'; SPEEDO_UI = '0'; SPEEDO_GPU_TIMINGS = '1'; SPEEDO_GI = '1'; SPEEDO_GI_CACHE_SETTLED_FRAMES = '257'
		SPEEDO_WINDOW_SIZE = $Size; SPEEDO_AUTOLOAD_MODEL = $Scene.Model; SPEEDO_AUTOLOAD_EXIT = "$Count"
		# (the scenes on the ground plane, without the ocean and the fog's banks of the defaults)
		SPEEDO_OCEAN = '0'; SPEEDO_GROUND_PLANE = '1'; SPEEDO_GROUND_PATTERN = 'checker'; SPEEDO_FOG_BANKS = '0'
	}
	foreach ($name in $Scene.Variables.Keys) { $all[$name] = $Scene.Variables[$name] }
	if ($Api) { $all.SPEEDO_GRAPHICS_API = $Api }
	$all.SPEEDO_ASYNC_COMPUTE = $Value
	$saved = @{}
	foreach ($name in $all.Keys)
	{
		$saved[$name] = [Environment]::GetEnvironmentVariable($name)
		Set-ClientVariable $name $all[$name]
	}
	try
	{
		$process = Start-Process -FilePath $client -ArgumentList '-u', "`"$User`"" -WorkingDirectory $root -PassThru -NoNewWindow `
			-RedirectStandardOutput $Log -RedirectStandardError "$Log.stderr"
		$null = $process.Handle # keeps the exit code available after the process exits (windows)
		$timedOut = -not $process.WaitForExit($timeout * 1000)
		if ($timedOut)
		{
			Stop-Client $process
			Add-Content -LiteralPath $Log "timed out after ${timeout}s"
		}
	}
	finally
	{
		foreach ($name in $saved.Keys) { Set-ClientVariable $name $saved[$name] }
	}
	if (Test-Path -LiteralPath "$Log.stderr")
	{
		Get-Content -LiteralPath "$Log.stderr" | Add-Content -LiteralPath $Log
		Remove-Item -LiteralPath "$Log.stderr" -ErrorAction SilentlyContinue
	}
	$text = Get-Content -LiteralPath $Log -Raw
	$number = { param($pattern) if ($text -match $pattern) { [double]::Parse($Matches[1], [Globalization.CultureInfo]::InvariantCulture) } else { [double]::NaN } }
	$frame = & $number '(?m)^frame time: ([0-9.]+) ms'
	return [pscustomobject]@{
		Ok = -not $timedOut -and $process.ExitCode -eq 0 -and -not [double]::IsNaN($frame)
		Exit = if ($timedOut) { 'timed out' } else { "exit $($process.ExitCode)" }
		Frame = $frame
		FrameScope = & $number '(?m)^  Frame: ([0-9.]+)'
		OnCompute = if ($text -match '(?m)^gpu passes on the compute queue: (.*)$') { $Matches[1].Trim() } else { '' }
		Log = $Log
	}
}

function Write-Report([string] $Line)
{
	Write-Host $Line
	Add-Content -LiteralPath $report $Line
}

function Format-Ms([double] $Value, [string] $Format = '0.000')
{
	if ([double]::IsNaN($Value)) { return 'n/a' }
	return $Value.ToString($Format, [Globalization.CultureInfo]::InvariantCulture)
}

function Get-Mean([double[]] $Values)
{
	if ($Values.Count -eq 0) { return [double]::NaN }
	return ($Values | Measure-Object -Average).Average
}

Enter-GpuLock 'asynccompute' (Test-GpuAlone)

$apiName = if ($Api) { $Api } else { "the platform's api" }
Write-Report "## Async compute: $Preset, $apiName, $Size, $Frames frames, $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$runCount = 0
$failedCount = 0
foreach ($sceneName in $Scenes)
{
	$scene = $sceneTable[$sceneName]
	if (-not $scene)
	{
		[Console]::Error.WriteLine("unknown scene '$sceneName' ($($sceneTable.Keys -join ', '))")
		exit 2
	}
	if (-not (Test-Path -LiteralPath $scene.Model))
	{
		[Console]::Error.WriteLine("${sceneName}: no model at '$($scene.Model)' (scripts/fetch-test-assets.ps1)")
		continue
	}
	Write-Host "== $sceneName"
	$warm = Invoke-Client $scene $null 300 (Join-Path $Work "$sceneName-warm.log")
	# (too short a run for a frame time: its exit says whether the scene loads and draws)
	Write-Host "  warm-up: $($warm.Exit)$(if ($warm.Exit -ne 'exit 0') { ", see $($warm.Log)" })"

	# each set's runs, a round after the other
	$results = @{}
	foreach ($set in $setTable) { $results[$set.Name] = @() }
	foreach ($round in 1..$Rounds)
	{
		foreach ($set in $setTable)
		{
			$result = Invoke-Client $scene $set.Value $Frames (Join-Path $Work "$sceneName-$($set.Name)-$round.log")
			$results[$set.Name] += $result
			$runCount++
			if (-not $result.Ok) { $failedCount++ }
			$line = if ($result.Ok) { "$(Format-Ms $result.Frame) ms" } else { "$($result.Exit), see $($result.Log)" }
			Write-Host "  round ${round}, $($set.Name): $line"
		}
	}

	# against the mean of the default set's runs (the first set's, where the default isn't among them)
	$baseName = if ('default' -in $setTable.Name) { 'default' } else { $setTable[0].Name }
	$base = Get-Mean @($results[$baseName] | Where-Object Ok | ForEach-Object Frame)
	Write-Report ''
	Write-Report "### $sceneName ($(($scene.Variables.Keys | Sort-Object | ForEach-Object { "$_=$($scene.Variables[$_])" }) -join ' '))"
	Write-Report ''
	Write-Report "| set | frame time, each round (ms) | mean | against $baseName | gpu Frame scope | on the compute queue |"
	Write-Report '|---|---|---|---|---|---|'
	foreach ($set in $setTable)
	{
		$runs = $results[$set.Name]
		$good = @($runs | Where-Object Ok)
		$each = ($runs | ForEach-Object { if ($_.Ok) { Format-Ms $_.Frame } else { $_.Exit } }) -join ', '
		$mean = Get-Mean @($good | ForEach-Object Frame)
		$against = if ($set.Name -eq $baseName -or [double]::IsNaN($mean) -or [double]::IsNaN($base)) { '' } else { Format-Ms ($mean - $base) '+0.000;-0.000' }
		$scope = Get-Mean @($good | ForEach-Object FrameScope | Where-Object { -not [double]::IsNaN($_) })
		$onCompute = if ($good.Count -eq 0) { '' } elseif ($good[-1].OnCompute) { $good[-1].OnCompute } else { 'none' }
		Write-Report "| $($set.Name) | $each | $(Format-Ms $mean) | $against | $(Format-Ms $scope) | $onCompute |"
	}
}
Write-Report ''
Write-Report "$failedCount of $runCount runs failed. Logs: $Work"
exit $(if ($failedCount -gt 0) { 1 } else { 0 })
