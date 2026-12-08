<#
.SYNOPSIS
The glTF research set's chart: every scene's reference beside each platform's capture of it.

.DESCRIPTION
Each platform's and backend's run of researchcompare.ps1 -Archive keeps its captures under -Captures/<platform>-<api>
(<scene>.jpg, at the reference's size) with its measures (measures.md: what made them, the date and commit, and per
scene the differences from the reference, the light overall and the frame time). This puts them together: for each
scene its reference (the scene's reference image, from the test assets: fetch-test-assets.ps1) and then every
platform's capture side by side, each labelled with how much brighter or darker it is than the reference and its frame
time, two scenes a row, the scenes most unlike their references first (by the mean over the platforms of the
difference blurred over 8 pixels), under a line per platform saying what made its captures. Beside the chart, -Chart
with .md holds the measures of every platform in one table, with a link to each platform's own.

A platform's set is made again by its own run (researchcompare.ps1 -Archive, on that platform); the chart can be made
again on any platform from the sets in the checkout (researchcompare.ps1 -Chart makes it after its archive). A scene a
platform has no capture of shows an empty cell there.

.EXAMPLE
pwsh scripts/researchchart.ps1 -Preset arm64-osx-clang-profile
#>
[CmdletBinding()]
param(
	[Parameter(Mandatory = $true)] [string] $Preset,
	[string] $Captures = 'docs/research-scenes/captures',
	[string] $Chart = 'docs/research-scenes/overview.jpg'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'research.ps1')
$exe = if ($IsWindows) { '.exe' } else { '' }
$sheetExe = Join-Path $root "build/$Preset/imagesheet$exe"
if (-not (Test-Path -LiteralPath $sheetExe -PathType Leaf)) { [Console]::Error.WriteLine("no ${sheetExe}: build preset '$Preset' first"); exit 2 }
$fontFile = Join-Path $root 'resources/fonts/Roboto-Medium.ttf' # the client's ui font, as researchcompare's sheets
$Captures = if ([IO.Path]::IsPathRooted($Captures)) { $Captures } else { Join-Path $root $Captures }
$chartPath = if ([IO.Path]::IsPathRooted($Chart)) { $Chart } else { Join-Path $root $Chart }
$scenesRoot = Get-ResearchScenesRoot $root
if (-not (Test-Path -LiteralPath $scenesRoot)) { [Console]::Error.WriteLine("no research scenes at ${scenesRoot}: fetch-test-assets.ps1 first"); exit 2 }
$invariant = [Globalization.CultureInfo]::InvariantCulture

# a platform's set: its folder's name for the label (<platform>-<api>: macos-metal, windows-vulkan, linux-vulkan, ...),
# the line saying what made it, and its scenes' measures from measures.md's table (researchcompare.ps1's Write-Measures:
# | Scene | Glass | Blurred | Sharp | Light | Mean | [Frame | Costliest passes |])
$platformNames = @{ macos = 'macOS'; windows = 'Windows'; linux = 'Linux' }
$apiNames = @{ metal = 'Metal'; vulkan = 'Vulkan'; d3d12 = 'D3D12' }
$platforms = @(foreach ($folder in Get-ChildItem -LiteralPath $Captures -Directory | Sort-Object Name)
{
	$measuresFile = Join-Path $folder.FullName 'measures.md'
	if (-not (Test-Path -LiteralPath $measuresFile)) { continue }
	$lines = @(Get-Content -LiteralPath $measuresFile)
	$madeOn = ($lines | Select-String -Pattern '(Captured.*)$' | Select-Object -First 1).Matches[0].Groups[1].Value
	$scenes = @{}
	foreach ($line in $lines)
	{
		# (a set written before the table had its Glass column has none)
		if ($line -notmatch '^\| ([^|]+?) \|(?: (yes)? ?\|)? ([\d.]+) \| ([\d.]+) \| ([+-][\d.]+) \| ([\d.]+) \|(?: ([\d.]+)? ?\|)?') { continue }
		$scenes[$Matches[1]] = [pscustomobject]@{
			Glass = $Matches[2] -eq 'yes'
			Blurred = [double]::Parse($Matches[3], $invariant)
			Light = [double]::Parse($Matches[5], $invariant)
			FrameMs = if ($Matches[7]) { [double]::Parse($Matches[7], $invariant) } else { $null }
		}
	}
	$os, $api = $folder.Name -split '-', 2
	$label = "$(if ($platformNames.ContainsKey($os)) { $platformNames[$os] } else { $os }) $(if ($apiNames.ContainsKey($api)) { $apiNames[$api] } else { $api })"
	[pscustomobject]@{ Name = $folder.Name; Folder = $folder.FullName; Label = $label; MadeOn = $madeOn; Scenes = $scenes }
})
if ($platforms.Count -eq 0) { [Console]::Error.WriteLine("no platform's captures (<dir>/measures.md) under $Captures"); exit 2 }

# the scenes: every one a platform measured, the most unlike their references first (the mean over the platforms that
# measured it of the blurred difference)
$sceneNames = @($platforms | ForEach-Object { $_.Scenes.Keys } | Sort-Object -Unique)
$ordered = @($sceneNames | ForEach-Object {
	$name = $_
	$measured = @($platforms | Where-Object { $_.Scenes.ContainsKey($name) } | ForEach-Object { $_.Scenes[$name] })
	$yaml = Join-Path $scenesRoot "$name/gltf/conversion.yaml"
	$reference = if (Test-Path -LiteralPath $yaml) { Read-Reference $yaml } else { $null }
	$image = if ($reference -and $reference.Image) { Join-Path $scenesRoot "$name/gltf/$($reference.Image)" } else { $null }
	[pscustomobject]@{
		Name = $name
		Glass = @($measured | Where-Object Glass).Count -gt 0
		Blurred = ($measured | Measure-Object -Property Blurred -Average).Average
		Reference = if ($image -and (Test-Path -LiteralPath $image)) { $image } else { $null }
		Renderer = if ($reference -and $reference.Renderer) { $reference.Renderer } else { 'Blender Cycles' }
	}
} | Sort-Object Blurred -Descending)

# the layout: a block per scene of the reference and each platform's capture (each image kept in shape in its cell), two
# blocks a row, under the lines saying what made each platform's captures and what the chart shows
$cell = 320
$cellHeight = 240
$label = 38 # the scene's line, then which image is which
$columns = 2
$blockWidth = $cell * (1 + $platforms.Count)
$header = 36 + 20 * $platforms.Count + 30
$width = $blockWidth * $columns
$height = $header + ($cellHeight + $label) * [Math]::Ceiling($ordered.Count / $columns)
$items = [Collections.Generic.List[string]]::new()
for ($p = 0; $p -lt $platforms.Count; $p++)
{
	$items.AddRange([string[]]@('--text', '6', "$(6 + 20 * $p)", "$($width - 12)", '17', "$($platforms[$p].Label): $($platforms[$p].MadeOn)"))
}
$title = "speedo against the glTF research set's path traced references on every platform, the scenes most unlike their references first. " +
	"Each scene: its reference, then each platform's capture, with how much brighter or darker it is overall than the reference and its frame time with balanced upscaling (at the size its platform's measures name)." +
	$(if (@($ordered | Where-Object Glass).Count -gt 0) { " Marked *: the scenes with glass, run at researchcompare.ps1's glass set (each platform's measures name it)." } else { '' })
$items.AddRange([string[]]@('--text', '6', "$(12 + 20 * $platforms.Count)", "$($width - 12)", '15', $title))
for ($i = 0; $i -lt $ordered.Count; $i++)
{
	$scene = $ordered[$i]
	$x = ($i % $columns) * $blockWidth
	$y = $header + [Math]::Floor($i / $columns) * ($cellHeight + $label)
	$items.AddRange([string[]]@('--text', "$($x + 6)", "$($y + 3)", "$($blockWidth - 12)", '15', "$($scene.Name)$(if ($scene.Glass) { '*' })"))
	if ($scene.Reference) { $items.AddRange([string[]]@('--image', $scene.Reference, "$x", "$($y + $label)", "$cell", "$cellHeight")) }
	$items.AddRange([string[]]@('--text', "$($x + 6)", "$($y + 21)", "$($cell - 12)", '13', "reference ($($scene.Renderer))"))
	for ($p = 0; $p -lt $platforms.Count; $p++)
	{
		$cellX = $x + $cell * (1 + $p)
		$capture = Join-Path $platforms[$p].Folder "$($scene.Name).jpg"
		if (Test-Path -LiteralPath $capture) { $items.AddRange([string[]]@('--image', $capture, "$cellX", "$($y + $label)", "$cell", "$cellHeight")) }
		$text = $platforms[$p].Label
		if ($platforms[$p].Scenes.ContainsKey($scene.Name))
		{
			$measure = $platforms[$p].Scenes[$scene.Name]
			# the overall light against the reference's as a share (the light is log2 of the mean linear luminances' quotient)
			$share = ([Math]::Pow(2.0, $measure.Light) - 1.0) * 100.0
			$text += ': ' + $(if ([Math]::Abs($share) -lt 0.5) { 'as bright' } elseif ($share -gt 0) { [string]::Format($invariant, '{0:F0}% brighter', $share) } else { [string]::Format($invariant, '{0:F0}% darker', -$share) })
			if ($null -ne $measure.FrameMs) { $text += [string]::Format($invariant, ', {0:F1} ms', $measure.FrameMs) }
		}
		else { $text += ': not captured' }
		$items.AddRange([string[]]@('--text', "$($cellX + 6)", "$($y + 21)", "$($cell - 12)", '13', $text))
	}
}
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $chartPath) | Out-Null
& $sheetExe compose $width $height --font $fontFile @items --out $chartPath --quality 88
if ($LASTEXITCODE -ne 0) { [Console]::Error.WriteLine("imagesheet couldn't make the chart"); exit 1 }
Write-Host "chart: $chartPath ($width x $height, $($ordered.Count) scenes, $($platforms.Count) platforms: $(($platforms | ForEach-Object Name) -join ', '))"

# the measures beside it: every platform's in one table (blurred, light, frame time), the scenes in the chart's order,
# each platform's own measures linked for the rest (the sharp difference, the mean, the costliest passes)
$measuresPath = [IO.Path]::ChangeExtension($chartPath, '.md')
$chartDirectory = Split-Path -Parent $chartPath
$lines = [Collections.Generic.List[string]]::new()
$lines.Add('# Research scenes: measures')
$lines.Add('')
$lines.Add("speedo against the glTF research set's path traced references on every platform, written by scripts/researchchart.ps1 with the chart beside it ($([IO.Path]::GetFileName($chartPath))) from each platform's captures and measures:")
$lines.Add('')
foreach ($platform in $platforms)
{
	$link = [IO.Path]::GetRelativePath($chartDirectory, (Join-Path $platform.Folder 'measures.md')) -replace '\\', '/'
	$lines.Add("- **$($platform.Label)** ([its measures]($link)): $($platform.MadeOn)")
}
$lines.Add('')
$lines.Add("- **Blurred**: the mean |log2| difference of the capture's and the reference's linear luminances blurred over 8 pixels, in stops (1 is twice or half the light): the lighting's error rather than its noise. The scenes are ordered by its mean over the platforms, the most unlike first.")
$lines.Add("- **Light**: log2 of the capture's mean linear luminance over the reference's, in stops: the light overall (+1 twice as bright, -1 half). The chart shows it as a share brighter or darker.")
$lines.Add("- **Frame**: the client's median frame time after the lighting settled, at the size each platform's measures name with balanced upscaling, in ms.")
$lines.Add("- **Glass**: the scenes with glass (a material with KHR_materials_transmission), run at researchcompare.ps1's glass set (each platform's measures name it).")
$lines.Add('')
$lines.Add("| Scene | Glass | $(($platforms | ForEach-Object { "$($_.Label) blurred | light | frame" }) -join ' | ') |")
$lines.Add("|---|---|$(($platforms | ForEach-Object { '---:|---:|---:' }) -join '|')|")
foreach ($scene in $ordered)
{
	$cells = foreach ($platform in $platforms)
	{
		if (-not $platform.Scenes.ContainsKey($scene.Name)) { ' | | '; continue }
		$measure = $platform.Scenes[$scene.Name]
		[string]::Format($invariant, '{0:F3} | {1:+0.000;-0.000} | {2}', $measure.Blurred, $measure.Light, $(if ($null -ne $measure.FrameMs) { [string]::Format($invariant, '{0:F2}', $measure.FrameMs) } else { '' }))
	}
	$lines.Add("| $($scene.Name) | $(if ($scene.Glass) { 'yes' }) | $($cells -join ' | ') |")
}
Set-Content -LiteralPath $measuresPath -Value $lines -Encoding utf8NoBOM
Write-Host "measures: $measuresPath"
