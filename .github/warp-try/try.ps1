# TEMPORARY, never for master: the variants of a pixel shader on WARP, a table of which lose the device
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot; $out = Join-Path $env:RUNNER_TEMP 'warp-try'; New-Item -ItemType Directory -Force $out | Out-Null
$get = { param($url, $to) Invoke-WebRequest $url -OutFile "$to.zip"; Expand-Archive "$to.zip" $to -Force }
& $get 'https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.9.2602.24/dxc_2026_05_27.zip' "$out/dxc"
& $get 'https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.warp/1.0.22/microsoft.direct3d.warp.1.0.22.nupkg' "$out/warp"
$dll = "$out/warp/build/native/bin/x64/d3d10warp.dll"; $dxc = "$out/dxc/bin/x64/dxc.exe"
$vs = & 'C:/Program Files (x86)/Microsoft Visual Studio/Installer/vswhere.exe' -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /std:c++20 /EHsc /O2 /I`"$out\dxc\inc`" /Fo`"$out\\`" /Fe`"$out\warprepro.exe`" `"$here\warprepro.cpp`""
if ($LASTEXITCODE) { throw 'cl' }
Copy-Item "$out/dxc/bin/x64/*.dll" $out
& $dxc -nologo -T vs_6_8 -E Vertex -enable-16bit-types -Fo "$out/vertex.dxil" "$here/vertex.hlsl"; if ($LASTEXITCODE) { throw 'vertex' }
$cdb = Get-ChildItem 'C:/Program Files (x86)/Windows Kits/10/Debuggers/x64/cdb.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName; Write-Host "cdb: $cdb"
$variants = Get-Content "$here/variants.txt" | Where-Object { $_ -and $_ -notmatch '^#' }
$shard = [int]$env:SHARD; $shards = [int]$env:SHARDS; $index = 0; $variants = @($variants | Where-Object { ($index++ % $shards) -eq $shard })
$results = $variants | ForEach-Object -ThrottleLimit 2 -Parallel {
	$name, $source, $options = $_.Split('|').Trim(); $out = $using:out; $here = $using:here
	$code = "$out/$name.dxil"; $clock = [Diagnostics.Stopwatch]::StartNew()
	if ($source -like '*.dxil') { Copy-Item "$here/$source" $code }
	else { & $using:dxc -nologo -no-warnings -T ps_6_8 -E FragmentTransparent -HV 2021 -enable-16bit-types @($options.Split(' ', [StringSplitOptions]::RemoveEmptyEntries)) -Fo $code "$here/$source" *> "$out/$name.dxc.log"
		if ($LASTEXITCODE) { return "{0,-24} DXC FAILED {1}" -f $name, ((Get-Content "$out/$name.dxc.log" -TotalCount 3) -join ' ') } }
	$compiled = $clock.Elapsed.TotalSeconds
	if ($options -match 'cdb') {
		& $using:cdb -G -y (Split-Path $using:dll) -cf "$here/cdb.txt" "$out/warprepro.exe" $using:dll "$out/vertex.dxil" $code *> "$out/$name.cdb.log"
		return "{0,-24} under the debugger: {1}" -f $name, ((Select-String "$out/$name.cdb.log" -Pattern '^RESULT|^== |^pipeline|Access violation' | ForEach-Object Line) -join ' / ') }
	$process = Start-Process "$out/warprepro.exe" -ArgumentList $using:dll, "$out/vertex.dxil", $code -NoNewWindow -PassThru -RedirectStandardOutput "$out/$name.log"
	$null = $process.Handle
	if (-not $process.WaitForExit(1500000)) { $process.Kill(); return "{0,-24} no end in 25 minutes: {1}" -f $name, ((Get-Content "$out/$name.log") -join ' / ') }
	"{0,-24} dxc {1:0} s, exit {2:x}: {3}" -f $name, $compiled, $process.ExitCode, ((Get-Content "$out/$name.log") -join ' / ')
} | ForEach-Object { Write-Host "$(Get-Date -Format HH:mm:ss) $_"; $_ }
$results | Set-Content "$out/results.txt"
Remove-Item -Recurse -Force "$out/dxc", "$out/warp"; Remove-Item "$out/*.dll", "$out/*.zip"
