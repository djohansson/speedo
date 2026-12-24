# TEMPORARY, never for master: the emitters check's capture client on WARP under cdb, every error WARP records printed with
# where in WARP it was (WarpPlatform::RecordError(hresult, return address, line)), and every thread's stack where it ends
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$out = Join-Path $env:RUNNER_TEMP 'warp-debug'
New-Item -ItemType Directory -Force $out, "$out/user" | Out-Null
$dll = & "$root/scripts/fetch-warp.ps1"
if (-not $dll) { throw 'no WARP' }
$package = Join-Path $out 'warp.zip'
Invoke-WebRequest 'https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.warp/1.0.22/microsoft.direct3d.warp.1.0.22.nupkg' -OutFile $package
if ((Get-FileHash $package).Hash -ne 'afc058f4d1066edc4231a38f3ab3592b1930f7287d4ac700e6a056e0874bb0be') { throw 'another package' }
Expand-Archive $package "$out/package"
$symbols = "$out/package/build/native/bin/x64"
$commands = @'
.lines -d
sxi eh
sxd ld
bu d3d10warp!PixelJITProcessor::Initialize ".printf \"\\n== PixelJIT \"; dd @r8 L10; gc"
bu d3d10warp!CProgram::AbortBuild ".printf \"\\n== AbortBuild hr %08x\\n\", @edx; r; kn 60; dq @rdi L4; dq @rbx L8; dq @rsi L20; dq poi(@rdi+8) L10; gc"
bu d3d10warp!WarpPlatform::RecordError ".printf \"\\n== RecordError hr %08x line %d, from \", @ecx, @r8d; ln @rdx; kc 30; gc"
g
.echo == STOPPED
.lastevent
kc 40
.echo == ALL THREADS
~*kc 24
.echo == MEMORY
!address -summary
q
'@
Set-Content "$out/commands.txt" $commands
$variables = [ordered]@{
	SPEEDO_GRAPHICS_API = 'd3d12'; SPEEDO_D3D12_WARP = $dll; SPEEDO_D3D12_VALIDATION = '1'; SPEEDO_RAY_QUERY = '1'; SPEEDO_GPU_HANG_TIMEOUT = '1800'; SPEEDO_TRACY = '0'
	SPEEDO_REPEATABLE = '1'; SPEEDO_HEADLESS = '1'; SPEEDO_UI = '0'; SPEEDO_QUALITY = 'device'; SPEEDO_WINDOW_SIZE = '640x360'; SPEEDO_AUTO_EXPOSURE = '0'; SPEEDO_EXPOSURE = '0'
	SPEEDO_TIME_FRAME_SECONDS = '0.0166667'; SPEEDO_YEAR = '2026'; SPEEDO_DAY_OF_YEAR = '172'; SPEEDO_TIME_OF_DAY = '10:30'; SPEEDO_TIME_SPEED = '0'; SPEEDO_LATITUDE = '57.7'
	SPEEDO_OCEAN = '0'; SPEEDO_GROUND_PLANE = '1'; SPEEDO_GROUND_PATTERN = 'checker'; SPEEDO_FOG_BANKS = '0'; SPEEDO_LENS = 'pinhole'; SPEEDO_LENS_GLARE = '0'; SPEEDO_UPSCALING = 'balanced'
	SPEEDO_AUTOLOAD_MODEL = "$env:SPEEDO_TEST_ASSETS/mcguire/CornellBox.zip"; SPEEDO_AUTOLOAD_EXIT = '32'; SPEEDO_CAPTURE = "$out/capture.bmp"
	SPEEDO_EMITTER_STRIDE = '4'; SPEEDO_DEBUG_VIEW = 'emitters'
}
foreach ($name in $variables.Keys) { [Environment]::SetEnvironmentVariable($name, $variables[$name]) }
Set-Location $root
& $env:CDB -G -y $symbols -cf "$out/commands.txt" "$root/build/$env:TRIPLET-profile/client.exe" -u "$out/user" *> "$out/cdb.log"
Write-Host "cdb exit $LASTEXITCODE"
Remove-Item $package; Remove-Item -Recurse "$out/package"
Select-String "$out/cdb.log" -Pattern '== RecordError|== AbortBuild|STOPPED|Removing Device' | Select-Object -First 40 | ForEach-Object Line
