<#
.SYNOPSIS
Fetches the checkout's Git LFS objects from the bucket several at a time, then checks the files out.

.DESCRIPTION
Git LFS gives the clone's transfer agent (scripts/lfs-b2.ps1) one object after another: one agent process at a time
(lfs.customtransfer.b2.concurrent false, see setup.ps1), whose requests come one by one. This fetches the objects the
checkout's files name (git lfs ls-files) that the clone doesn't hold, -Jobs at a time on threads of this one PowerShell
(no PowerShells started side by side, which crashed), as the agent does: an anonymous https GET from the public bucket
(speedo/lfs/<sha256>), written to Git LFS's temporary directory (git lfs env's TempDir, beside the objects, so that the
rename into place stays on one drive) and checked by its size and SHA-256, then renamed into Git LFS's object store
(LocalMediaDir, <sha256's first two>/<next two>/<sha256>). Then git lfs checkout puts the files in the working tree from
the store, with no transfers; a git lfs pull afterwards finds nothing to fetch. setup.ps1 runs it before its pull.

Exits 1 naming each object that failed (the rest are kept: a run again fetches only what's missing).

In a terminal it shows a bar for the whole (objects, megabytes and the rate) and one under it a fetch in flight.

.EXAMPLE
scripts/lfs-prefetch.ps1 -Jobs 16
#>
[CmdletBinding(PositionalBinding = $false)]
param(
	# (each fetch is mostly the request's wait, so the time falls with the count: the 282 objects, 38.7 MB, took 47 s 8 at
	# a time, 23 s 16 at a time and 12 s 32 at a time, where Git LFS's serial pull took 370 s)
	[ValidateRange(1, 64)] [int] $Jobs = 32
)

$ErrorActionPreference = 'Stop'

. "$PSScriptRoot/binarycache.ps1"

$Root = Split-Path $PSScriptRoot -Parent

# git lfs env's values by name
$LfsEnv = @{}
foreach ($Line in (git -C $Root lfs env 2>$null))
{
	if ($Line -match '^(\w+)=(.*)$') { $LfsEnv[$Matches[1]] = $Matches[2] }
}
if ($LASTEXITCODE -ne 0 -or -not $LfsEnv.LocalMediaDir -or -not $LfsEnv.TempDir)
{
	throw "git lfs env names no LocalMediaDir and TempDir (exit code $LASTEXITCODE): is Git LFS installed (see scripts/platforms)?"
}
$MediaDir = $LfsEnv.LocalMediaDir
$TempDir = $LfsEnv.TempDir
New-Item -ItemType Directory -Force -Path $TempDir | Out-Null

$Listing = git -C $Root lfs ls-files --json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw "git lfs ls-files failed with exit code $LASTEXITCODE" }
$Files = @($Listing.files | Where-Object { $_ })

# each object once (files of the same bytes share one), where the store doesn't hold it at its size
$Objects = @($Files | Group-Object oid | ForEach-Object { $_.Group[0] } | Where-Object {
		$Path = Join-Path $MediaDir $_.oid.Substring(0, 2) $_.oid.Substring(2, 2) $_.oid
		-not ((Test-Path -LiteralPath $Path) -and (Get-Item -LiteralPath $Path).Length -eq $_.size)
	})

$Bytes = [long]($Objects | Measure-Object -Property size -Sum).Sum
Write-Host ("{0} files, {1} objects to fetch ({2:N1} MB), {3} at a time" -f $Files.Count, $Objects.Count, ($Bytes / 1MB), $Jobs)

# the threads say what they fetch and what they finished through these, and this thread draws the progress from them:
# a bar for the whole (objects and bytes) and one under it a fetch in flight (Write-Progress from the threads themselves
# would draw over each other)
$InFlight = [System.Collections.Concurrent.ConcurrentDictionary[string, string]]::new()
$Finished = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
$Timer = [System.Diagnostics.Stopwatch]::StartNew()
$BucketRequest = ${function:Invoke-BucketRequest}.ToString() # a thread has none of this one's functions
$Job = $Objects | ForEach-Object -ThrottleLimit $Jobs -AsJob -Parallel {
	$ProgressPreference = 'SilentlyContinue'
	${function:Invoke-BucketRequest} = $using:BucketRequest
	$InFlight = $using:InFlight
	$Finished = $using:Finished
	$Oid = $_.oid
	$Size = [long]$_.size
	$Name = $_.name
	$Url = "https://$($using:BinaryCacheEndpoint)/$($using:BinaryCacheBucket)/speedo/lfs/$Oid"
	$Temp = Join-Path $using:TempDir "speedo-lfs-prefetch-$Oid"
	$Target = Join-Path $using:MediaDir $Oid.Substring(0, 2) $Oid.Substring(2, 2) $Oid
	$null = $InFlight.TryAdd($Oid, ("{0} ({1:N1} MB)" -f (Split-Path $Name -Leaf), ($Size / 1MB)))
	$Failure = $null
	try
	{
		Invoke-BucketRequest @{ Uri = $Url; OutFile = $Temp } | Out-Null
		$Length = (Get-Item -LiteralPath $Temp).Length
		$Hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $Temp).Hash.ToLowerInvariant()
		if ($Length -ne $Size -or $Hash -ne $Oid)
		{
			throw "the bucket's object is $Length bytes with the SHA-256 $Hash, the pointer's $Size bytes"
		}
		New-Item -ItemType Directory -Force -Path (Split-Path $Target -Parent) | Out-Null
		Move-Item -LiteralPath $Temp -Destination $Target -Force
	}
	catch
	{
		Remove-Item -LiteralPath $Temp -Force -ErrorAction SilentlyContinue
		$Failure = "$Oid ($Name): $($_.Exception.Message)"
	}
	finally
	{
		$Finished.Enqueue([pscustomobject]@{ Size = $Size; Failure = $Failure })
		$null = $InFlight.TryRemove($Oid, [ref]$null)
	}
}

$Activity = 'Fetching Git LFS objects'
$Failures = [System.Collections.Generic.List[string]]::new()
$DoneCount = 0
$DoneBytes = [long]0
$Shown = 0 # the bars under the whole's drawn last time
do
{
	$Running = $Job.State -eq 'Running' -or $Job.State -eq 'NotStarted'
	$Item = $null
	while ($Finished.TryDequeue([ref]$Item))
	{
		$DoneCount++
		$DoneBytes += $Item.Size
		if ($Item.Failure) { $Failures.Add($Item.Failure) }
	}
	$Percent = if ($Bytes -gt 0) { [int](100 * $DoneBytes / $Bytes) } else { 100 }
	$Status = "{0} of {1} objects, {2:N1} of {3:N1} MB, {4:N1} MB/s" -f $DoneCount, $Objects.Count, ($DoneBytes / 1MB), ($Bytes / 1MB),
		($DoneBytes / 1MB / [math]::Max($Timer.Elapsed.TotalSeconds, 0.001))
	Write-Progress -Id 1 -Activity $Activity -Status $Status -PercentComplete ([math]::Min($Percent, 100))
	$Names = @($InFlight.Values | Sort-Object | Select-Object -First $Jobs)
	for ($Slot = 0; $Slot -lt [math]::Max($Names.Count, $Shown); $Slot++)
	{
		if ($Slot -lt $Names.Count) { Write-Progress -Id (2 + $Slot) -ParentId 1 -Activity $Names[$Slot] -Status 'fetching' }
		else { Write-Progress -Id (2 + $Slot) -ParentId 1 -Activity 'done' -Completed }
	}
	$Shown = $Names.Count
	if ($Running) { Start-Sleep -Milliseconds 100 }
} while ($Running -or -not $Finished.IsEmpty)
for ($Slot = 0; $Slot -lt $Jobs; $Slot++) { Write-Progress -Id (2 + $Slot) -ParentId 1 -Activity 'done' -Completed }
Write-Progress -Id 1 -Activity $Activity -Completed
# (what a thread threw outside its own try, which the job holds)
Receive-Job -Job $Job -Wait -AutoRemoveJob
$Timer.Stop()
Write-Host ("fetched {0} of {1} in {2:N1} s" -f ($DoneCount - $Failures.Count), $Objects.Count, $Timer.Elapsed.TotalSeconds)
if ($DoneCount -ne $Objects.Count) { $Failures.Add("$($Objects.Count - $DoneCount) objects never finished") }
if ($Failures.Count -gt 0)
{
	foreach ($Failure in $Failures) { [Console]::Error.WriteLine("failed: $Failure") }
	exit 1
}

# the working tree's pointers replaced by their files, from the store
git -C $Root lfs checkout
if ($LASTEXITCODE -ne 0) { throw "git lfs checkout failed with exit code $LASTEXITCODE" }
