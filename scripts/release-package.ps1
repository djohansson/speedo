<#
.SYNOPSIS
Builds this platform's release preset, packages it and attaches the package to a tag's draft release: macOS's, which
the release workflow doesn't make.

.DESCRIPTION
macOS's package is made on a Mac whose gpu has Metal 4 (the user's call, 2026-12-02): package.ps1 records the pipelines'
binary archive by running the build's client on Metal, which GitHub's macOS runners can't (their paravirtual gpu has no
Metal 4, and the Metal device fails hard without it: docs/notes/build.md, "CI"). So the release workflow packages Windows
and Linux, and this script, run here once the workflow's Prepare job has made the tag's draft release, packages macOS.

It configures and builds the release preset (this platform's unless -Preset), runs package.ps1 on it and writes the
package's sha256 beside it ("<hash>  <name>", as the workflow does). With -Tag v<version> it first checks that the
checkout is that tag's commit with no changes to tracked files, and that the tag's draft release exists, and at the end
attaches the package and its sha256 to the release (gh release upload --clobber, so a second run replaces them).
Without -Tag it packages alone: a test of the packaging. Prints the package's path.

.EXAMPLE
scripts/release-package.ps1 -Tag v1.0.2

.EXAMPLE
scripts/release-package.ps1
#>
param(
	[string] $Tag,
	[string] $Preset
)

$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
if (-not $Preset)
{
	$Preset = if ($IsMacOS) { 'arm64-osx-clang-release' } elseif ($IsWindows) { 'x64-windows-clang-release' } else { 'x64-linux-clang-release' }
}

# a tool's output to the host, so that the script's output is the package's path alone
function Invoke-Native
{
	$command, $arguments = $args
	& $command @arguments | Out-Host
	if ($LASTEXITCODE -ne 0)
	{
		throw "$command $($arguments -join ' ') failed ($LASTEXITCODE)"
	}
}

if ($Tag)
{
	# the tag's own build: its commit checked out, src/version.h's version (the package's name) the tag's, and the draft
	# made by the workflow (published by hand once checked, after which nothing is attached here)
	$version = "$(& (Join-Path $PSScriptRoot 'version.ps1'))"
	if ($Tag -ne "v$version")
	{
		throw "the tag $Tag isn't src/version.h's version, v$version"
	}
	$tagCommit = & git -C $root rev-parse --quiet --verify "refs/tags/$Tag^{commit}"
	if ($LASTEXITCODE -ne 0)
	{
		throw "no tag $Tag here: git fetch origin tag $Tag, then git checkout $Tag"
	}
	$head = & git -C $root rev-parse HEAD
	if ($head -ne $tagCommit)
	{
		throw "the checkout is $($head.Substring(0, 9)), not ${Tag}'s $($tagCommit.Substring(0, 9)): git checkout $Tag"
	}
	if (& git -C $root status --porcelain --untracked-files=no)
	{
		throw 'tracked files have changes: the package would not be the tag''s'
	}
	$release = & gh release view $Tag --json isDraft --jq .isDraft 2>$null
	if ($LASTEXITCODE -ne 0)
	{
		throw "no release $Tag yet: the release workflow's Prepare job makes the draft once the tag is pushed"
	}
	if ($release -ne 'true')
	{
		throw "the release $Tag is published already: attach to a draft only"
	}
}

# as the workflow builds it: the preset's configure and build, the preset's environment with them
Push-Location $root
try
{
	Invoke-Native cmake --preset $Preset
	Invoke-Native cmake --build "build/$Preset"
}
finally
{
	Pop-Location
}

$package = & (Join-Path $PSScriptRoot 'package.ps1') -Preset $Preset | Select-Object -Last 1
$name = Split-Path -Leaf $package
$hash = (Get-FileHash -Algorithm SHA256 $package).Hash.ToLowerInvariant()
"$hash  $name" | Set-Content -NoNewline "$package.sha256"
Write-Host "$name sha256 $hash"

# macOS: the system the package needs (Info.plist's LSMinimumSystemVersion, the binaries' too: the building SDK's major
# version, see docs/notes/build.md's packages), which the release notes and README.md tell users. A newer SDK raises it:
# where the notes say another, a release isn't attached to (a test packaging warns)
if ($IsMacOS)
{
	$plist = Join-Path $root 'build/package/stage/Speedo.app/Contents/Info.plist'
	$minimum = & plutil -extract LSMinimumSystemVersion raw $plist
	if ($LASTEXITCODE -ne 0)
	{
		throw "no LSMinimumSystemVersion in $plist"
	}
	Write-Host "$name needs macOS $minimum or later"
	$major = ($minimum -split '\.')[0]
	$notes = Get-Content -Raw (Join-Path $root 'scripts/package/release-notes.md')
	if ($notes -notmatch "macOS $major or later")
	{
		$message = "the package needs macOS $minimum, which scripts/package/release-notes.md doesn't say: update it and README.md's Installing (and the draft's notes, made from the file when the tag was pushed)"
		if ($Tag)
		{
			throw $message
		}
		Write-Warning $message
	}
}

if ($Tag)
{
	Invoke-Native gh release upload $Tag $package "$package.sha256" --clobber
	Write-Host "attached $name and its sha256 to the draft release $Tag"
}
Write-Output $package
