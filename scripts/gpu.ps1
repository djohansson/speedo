# what the scripts that run clients share (assettest.ps1, visualtest.ps1, researchcompare.ps1, dot-sourced): the gpu's
# lock, stopping a client that ran past its time, and how many clients run at once by default (Get-ClientJobs).
#
# the gpu's lock, on macOS alone: Windows and Linux run their clients side by side whatever they trace, and take none
# (the user's call, 2026-11-28). on macOS a client tracing with hardware ray queries (SPEEDO_RAY_QUERY=1: Metal's ray
# tracing, or KosmicKrisp's) hangs or restarts the gpu when other gpu work runs beside it (Apple's bugs, see
# docs/notes/indirect-lighting.md, "Hardware ray queries"): visualtest's ray query checks run beside the quick tier hung
# it, and a tier client was left stuck in the kernel (2026-11-27). so a run whose clients take ray queries there takes
# the lock alone, and every other run shares it: either waits for the other, whoever started it. a file lock
# (temp/gpu.lock: flock on Unix, a share mode on Windows, through .NET's FileShare), which the system lets go when the
# process holding it ends, however it ends; who holds it is noted beside it (temp/gpu.lock.d/<pid>), for a run that
# waits to say what it waits for.

# whether a run takes the lock alone: on macOS where its clients take ray queries (the variable set, or set by the run
# for its clients)
function Test-GpuAlone([string[]] $RayQueryValues = @())
{
	if (-not $IsMacOS) { return $false }
	return $env:SPEEDO_RAY_QUERY -eq '1' -or $RayQueryValues -contains '1'
}

# takes the lock (alone, or shared), waiting as long as it takes and saying what it waits for (every 5 minutes again);
# held until the script's process ends. name: the run's, for the note. nothing off macOS
function Enter-GpuLock([string] $Name, [bool] $Alone)
{
	if (-not $IsMacOS) { return }
	$directory = Join-Path (Split-Path -Parent $PSScriptRoot) 'temp'
	$notes = Join-Path $directory 'gpu.lock.d'
	New-Item -ItemType Directory -Force -Path $notes | Out-Null
	$path = Join-Path $directory 'gpu.lock'
	$share = if ($Alone) { [IO.FileShare]::None } else { [IO.FileShare]::ReadWrite }
	# (a run waiting to take it alone says so, and a shared one waits behind it: else shared runs, one starting as another
	# ends, could keep it from ever getting it)
	$waiting = Join-Path $notes "waiting-$PID"
	if ($Alone) { Set-Content -LiteralPath $waiting -Value $Name }
	$said = [datetime]::MinValue
	while ($true)
	{
		try
		{
			if (-not $Alone -and (Test-GpuLockWaiter $notes)) { throw [IO.IOException]::new('a run waits to take it alone') }
			$script:gpuLock = [IO.FileStream]::new($path, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, $share)
			break
		}
		catch [IO.IOException]
		{
			if (((Get-Date) - $said).TotalMinutes -ge 5)
			{
				$holders = @(Get-GpuLockHolders $notes)
				$held = if ($holders.Count -gt 0) { $holders -join '; ' } else { 'a run that left no note' }
				[Console]::Error.WriteLine("waiting for the gpu ($(if ($Alone) { 'alone, ray queries on macOS' } else { 'shared' })): held by $held")
				$said = Get-Date
			}
			Start-Sleep -Seconds 2
		}
	}
	Remove-GpuLockNote $waiting
	$note = "$Name ($(if ($Alone) { 'alone' } else { 'shared' }), pid $PID, since $((Get-Date).ToString('HH:mm:ss')))"
	Set-Content -LiteralPath (Join-Path $notes "$PID") -Value $note
}

# a note removed, if it is still there: another run may clean up the same stale note at the same time, and the
# removal of one already gone fails even with -ErrorAction SilentlyContinue (the provider's error at the race), which
# in a script whose $ErrorActionPreference is Stop ended it
function Remove-GpuLockNote([string] $Path)
{
	try { Remove-Item -LiteralPath $Path -ErrorAction Stop } catch { }
}

# whether a run of a process still there waits to take the lock alone (its note waiting-<pid>; those of processes gone
# removed)
function Test-GpuLockWaiter([string] $Notes)
{
	$any = $false
	foreach ($file in Get-ChildItem -LiteralPath $Notes -File -Filter 'waiting-*' -ErrorAction SilentlyContinue)
	{
		$id = $file.Name.Substring('waiting-'.Length) -as [int]
		if ($id -and (Get-Process -Id $id -ErrorAction SilentlyContinue)) { $any = $true }
		else { Remove-GpuLockNote $file.FullName }
	}
	return $any
}

# the notes of the processes holding the lock, those of processes gone removed
function Get-GpuLockHolders([string] $Notes)
{
	foreach ($file in Get-ChildItem -LiteralPath $Notes -File -ErrorAction SilentlyContinue)
	{
		if ($file.Name.StartsWith('waiting-')) { continue }
		$id = $file.Name -as [int]
		if ($id -and (Get-Process -Id $id -ErrorAction SilentlyContinue))
		{
			Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue | Select-Object -First 1
		}
		else
		{
			Remove-GpuLockNote $file.FullName
		}
	}
}

# stops a client past its time: killed with what it started, then waited for, a while. false where it hasn't ended by
# then: on macOS a client stuck in the kernel after the gpu hung (state E in ps) outlives a SIGKILL, and a wait without
# an end on one held the quick tier for 10 hours (2026-11-27). the gpu is wedged then, and only a reboot frees it: the
# caller stops its run (see Write-GpuWedged)
#   (SPEEDO_CLIENT_KILL_WAIT_SECONDS: how long, 30 by default. a test's: at 0 the wait ends before the kill is through,
#   as a client that doesn't end does, to see a run stop)
function Stop-Client([Diagnostics.Process] $Process, [int] $Seconds = $(if ($env:SPEEDO_CLIENT_KILL_WAIT_SECONDS) { [int]$env:SPEEDO_CLIENT_KILL_WAIT_SECONDS } else { 30 }))
{
	try { $Process.Kill($true) } catch [InvalidOperationException] { }
	return $Process.WaitForExit($Seconds * 1000)
}

function Write-GpuWedged([Diagnostics.Process] $Process, [string] $Log)
{
	$state = if (-not $IsWindows) { (& ps -o stat= -p $Process.Id 2>$null) -join '' } else { '' }
	[Console]::Error.WriteLine("STOP: a client (pid $($Process.Id)$(if ($state) { ", state $($state.Trim())" })) didn't end when killed: the gpu is likely wedged, and only a reboot frees it. the run stops here (log: $Log)")
}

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
		[Console]::Error.WriteLine("couldn't read the machine's memory ($($_.Exception.Message)): the cores' bound alone")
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
