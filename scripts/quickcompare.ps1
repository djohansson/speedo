<#
.SYNOPSIS
The visual A/B check: the quick tier's captures against their references, the frames the quick tier made before.

.DESCRIPTION
scripts/assettest.ps1 -Captures <dir> saves each client run's last frame, pinned to repeat (docs/visual-testing-plan.md,
"The quick tier's A/B check"), as <dir>/<label>.bmp. This compares each with the reference of its label,
<references>/<label>.png (-References, default resources/test-references/quick/<platform>: one set per platform, the label
naming the graphics api), by build/<preset>/imagecompare: the mean |log2| luminance difference blurred over 8 pixels
(the lighting's change rather than its noise) and the share of the pixels past 16 levels (a region gone wrong). A
capture differs past -Blurred (stops, default 0.01: two runs of one build on warm caches differ by up to 0.006, but where they don't repeat) or -Over (percent, default 1: up to 0.8).

Prints the captures that differ, the largest first, and the counts: the same, differing, new (no reference) and the
references with no capture (a run gone, or not run; but the warm-up's, which assettest runs only with clients side by side, -Jobs over 1). The differing ones' sheets (the reference, the capture and their
difference amplified 16 times, side by side) go to -Review (default temp/review/runs/<nn>-quick-ab, the last 10 runs
kept). Exits with 1 where any differs or is missing, 2 on an error.

-Update makes the captures the references (as pngs, by build/<preset>/imagesheet): after a change that is meant to
change the pictures, reviewed, or to start a platform's set. The references are Git LFS's (.gitattributes).

.EXAMPLE
pwsh -Command '$p = & scripts/fetch-test-assets.ps1 -Quick; & scripts/assettest.ps1 -Preset arm64-osx-clang-profile -Client -Validate -Headless -Work temp/quick -Captures temp/quick/captures @p'
pwsh scripts/quickcompare.ps1 -Preset arm64-osx-clang-profile -Captures temp/quick/captures
#>
param(
	[Parameter(Mandatory = $true)] [string] $Preset,
	[Parameter(Mandatory = $true)] [string] $Captures,
	[string] $References,
	[string] $Review,
	[double] $Blurred = 0.01,
	[double] $Over = 1.0,
	[switch] $Update
)

$ErrorActionPreference = 'Stop'
# its numbers printed alike on every machine (a decimal point, not the locale's)
[System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::InvariantCulture

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$build = Join-Path $root "build/$Preset"
$exe = $IsWindows ? '.exe' : ''
$compareExe = Join-Path $build "imagecompare$exe"
$sheetExe = Join-Path $build "imagesheet$exe"
foreach ($tool in $compareExe, $sheetExe)
{
	if (!(Test-Path -LiteralPath $tool)) { [Console]::Error.WriteLine("$tool is missing: cmake --preset $Preset && cmake --build build/$Preset"); exit 2 }
}
$platform = $IsWindows ? 'windows' : ($IsMacOS ? 'macos' : 'linux')
if (!$References) { $References = Join-Path $root "resources/test-references/quick/$platform" }
$captureFiles = @(Get-ChildItem -LiteralPath $Captures -Filter '*.bmp' -File | Sort-Object Name)
if ($captureFiles.Count -eq 0) { [Console]::Error.WriteLine("no captures in $Captures"); exit 2 }

# an image's pixel size, "<width> <height>"
function Get-ImageSize([string] $Path)
{
	$size = & $sheetExe size $Path
	if ($LASTEXITCODE -ne 0) { throw "imagesheet size $Path failed" }
	$size -split ' ' | ForEach-Object { [int]$_ }
}

if ($Update)
{
	New-Item -ItemType Directory -Force -Path $References | Out-Null
	foreach ($capture in $captureFiles)
	{
		$width, $height = Get-ImageSize $capture.FullName
		$reference = Join-Path $References "$($capture.BaseName).png"
		& $sheetExe compose $width $height --image $capture.FullName 0 0 $width $height --out $reference
		if ($LASTEXITCODE -ne 0) { throw "imagesheet compose $($capture.Name) failed" }
	}
	Write-Host "$($captureFiles.Count) references written to $References"
	exit 0
}

if (!$Review)
{
	$runs = Join-Path $root 'temp/review/runs'
	New-Item -ItemType Directory -Force -Path $runs | Out-Null
	$last = @(Get-ChildItem -LiteralPath $runs -Directory | ForEach-Object { if ($_.Name -match '^(\d+)-') { [int]$Matches[1] } } | Sort-Object)[-1]
	$Review = Join-Path $runs ('{0:D2}-quick-ab' -f ($last + 1))
	# the last 10 runs kept
	@(Get-ChildItem -LiteralPath $runs -Directory | Where-Object Name -Match '^\d+-' | Sort-Object { [int]($_.Name -split '-')[0] }) |
		Select-Object -SkipLast 9 | Remove-Item -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $Review | Out-Null

$results = [System.Collections.Generic.List[object]]::new()
foreach ($capture in $captureFiles)
{
	$label = $capture.BaseName
	$reference = Join-Path $References "$label.png"
	if (!(Test-Path -LiteralPath $reference))
	{
		$results.Add([pscustomobject]@{ Label = $label; State = 'new'; Blurred = 0.0; Over = 0.0 })
		continue
	}
	$diff = Join-Path $Review "$label-diff.bmp"
	$output = & $compareExe $reference $capture.FullName --diff $diff 2>&1
	if ($LASTEXITCODE -eq 2) { throw "imagecompare $label failed: $($output -join ' ')" }
	$blurredStops = if (($output -join "`n") -match 'mean \|log2\| luminance: [0-9.]+ stops, ([0-9.]+) blurred') { [double]$Matches[1] } else { throw "imagecompare $label printed no luminance difference" }
	$overPercent = if (($output -join "`n") -match 'pixels past 16 levels: ([0-9.]+)%') { [double]$Matches[1] } else { 0.0 }
	$differs = $blurredStops -gt $Blurred -or $overPercent -gt $Over
	$results.Add([pscustomobject]@{ Label = $label; State = $differs ? 'differs' : 'same'; Blurred = $blurredStops; Over = $overPercent })
	if ($differs)
	{
		# the reference, the capture and the difference side by side, each named
		$width, $height = Get-ImageSize $capture.FullName
		$text = [Math]::Max(12, [int]($height / 18))
		$sheetHeight = $height + 2 * $text
		& $sheetExe compose (3 * $width) $sheetHeight `
			--image $reference 0 (2 * $text) $width $height --image $capture.FullName $width (2 * $text) $width $height --image $diff (2 * $width) (2 * $text) $width $height `
			--text 4 2 ($width - 8) $text "reference: $label" --text ($width + 4) 2 ($width - 8) $text ('capture: {0:N3} stops blurred, {1:N2}% past 16 levels' -f $blurredStops, $overPercent) `
			--text (2 * $width + 4) 2 ($width - 8) $text 'difference x16' --out (Join-Path $Review "$label.png")
		if ($LASTEXITCODE -ne 0) { throw "imagesheet compose $label failed" }
	}
	Remove-Item -LiteralPath $diff -ErrorAction SilentlyContinue
}

$labels = @($captureFiles | ForEach-Object BaseName)
# the warm-up's references aside: assettest runs a warm-up (the sky alone, a graphics api's first client) only with clients side by side
$missing = @(if (Test-Path -LiteralPath $References) { Get-ChildItem -LiteralPath $References -Filter '*.png' -File | Where-Object { $labels -notcontains $_.BaseName -and $_.BaseName -notmatch '^warm-up(-[a-z0-9]+)?$' } | ForEach-Object BaseName })

$differing = @($results | Where-Object State -EQ 'differs' | Sort-Object Blurred -Descending)
foreach ($result in $differing)
{
	Write-Host ('DIFFERS {0}: {1:N3} stops blurred, {2:N2}% of the pixels past 16 levels' -f $result.Label, $result.Blurred, $result.Over)
}
foreach ($result in $results | Where-Object State -EQ 'new') { Write-Host "NEW $($result.Label): no reference" }
foreach ($label in $missing) { Write-Host "MISSING $label`: a reference with no capture" }
$same = @($results | Where-Object State -EQ 'same').Count
Write-Host ("quick A/B: {0} same, {1} differ, {2} new, {3} missing (references {4}; sheets of those that differ in {5})" -f `
	$same, $differing.Count, @($results | Where-Object State -EQ 'new').Count, $missing.Count, $References, $Review)
if ($differing.Count -gt 0 -or $missing.Count -gt 0) { exit 1 }
exit 0
