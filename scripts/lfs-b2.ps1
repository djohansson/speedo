<#
.SYNOPSIS
Git LFS's standalone transfer agent for the repository's large files: their objects in the binary cache's B2 bucket.

.DESCRIPTION
Git LFS keeps a file a .gitattributes rule names (filter=lfs: images, models, fonts, see there) out of Git's objects: a
commit holds a pointer (its SHA-256 and size), and the file's bytes are an object this agent stores and fetches, under
the prefix speedo/lfs/ of the bucket vcpkg's and FASTBuild's caches use (scripts/binarycache.ps1). The bucket is public:
a download is an anonymous https GET, checked by its SHA-256. An upload (a push, by Git LFS's pre-push hook) goes through
the AWS CLI's S3 support at B2's endpoint, with the AWS CLI's credentials (AWS_PROFILE, or AWS_ACCESS_KEY_ID and
AWS_SECRET_ACCESS_KEY: a B2 application key scoped to the bucket, as the caches' writes take; else its profile b2 where
there is one), never in the repository; an object the bucket holds already is not uploaded again.

setup.ps1 makes it the clone's agent (lfs.standalonetransferagent, lfs.customtransfer.b2.*: Git LFS takes no agent from the
repository's .lfsconfig) and fetches the files. Git LFS runs it, speaking its custom transfer protocol (one JSON object a
line on stdin and stdout, https://github.com/git-lfs/git-lfs/blob/main/docs/custom-transfers.md); its messages go to
stderr.
#>

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

. "$PSScriptRoot/binarycache.ps1"

$LfsPrefix = 'speedo/lfs/'

function Get-LfsObjectKey([string] $Oid) { "$LfsPrefix$Oid" }
function Get-LfsObjectUrl([string] $Oid) { "https://$BinaryCacheEndpoint/$BinaryCacheBucket/$(Get-LfsObjectKey $Oid)" }

function Write-Event($Event)
{
	[Console]::Out.WriteLine(($Event | ConvertTo-Json -Compress -Depth 4))
	[Console]::Out.Flush()
}

function Write-Complete([string] $Oid, [string] $Path, [string] $ErrorMessage)
{
	$Event = [ordered]@{ event = 'complete'; oid = $Oid }
	if ($ErrorMessage)
	{
		$Event.error = [ordered]@{ code = 2; message = $ErrorMessage }
	}
	elseif ($Path)
	{
		$Event.path = $Path
	}
	Write-Event $Event
}

function Write-LfsProgress([string] $Oid, [long] $Size)
{
	Write-Event ([ordered]@{ event = 'progress'; oid = $Oid; bytesSoFar = $Size; bytesSinceLast = $Size })
}

# whether the bucket holds an object (an anonymous HEAD)
function Test-LfsObject([string] $Oid)
{
	try
	{
		$Response = Invoke-WebRequest -Method Head -Uri (Get-LfsObjectUrl $Oid) -MaximumRetryCount 3 -RetryIntervalSec 2
		return $Response.StatusCode -eq 200
	}
	catch
	{
		if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404) { return $false }
		throw
	}
}

# where a download is written: Git LFS's own temporary directory (git lfs env's TempDir: the clone's .git/lfs/tmp, or
# lfs.storage's), on the drive of the objects it renames the file into. The system's temporary directory is on another
# drive where the clone isn't on the system drive (Windows), and a rename can't move a file across drives
$script:LfsTempDir = $null
function Get-LfsTempDir
{
	if (!$script:LfsTempDir)
	{
		$Line = git lfs env 2>$null | Where-Object { $_ -like 'TempDir=*' } | Select-Object -First 1
		if (!$Line) { throw "git lfs env names no TempDir (exit code $LASTEXITCODE)" }
		$script:LfsTempDir = $Line.Substring('TempDir='.Length)
		New-Item -ItemType Directory -Force -Path $script:LfsTempDir | Out-Null
	}
	return $script:LfsTempDir
}

function Receive-LfsObject($Request)
{
	$Oid = $Request.oid
	$Path = $null
	try
	{
		$Path = Join-Path (Get-LfsTempDir) "speedo-lfs-$Oid"
		Invoke-WebRequest -Uri (Get-LfsObjectUrl $Oid) -OutFile $Path -MaximumRetryCount 3 -RetryIntervalSec 2
		$Hash = (Get-FileHash -Algorithm SHA256 -Path $Path).Hash.ToLowerInvariant()
		if ($Hash -ne $Oid)
		{
			Remove-Item -Force -Path $Path -ErrorAction SilentlyContinue
			Write-Complete $Oid $null "the bucket's object $(Get-LfsObjectKey $Oid) has the SHA-256 $Hash"
			return
		}
		Write-LfsProgress $Oid $Request.size
		Write-Complete $Oid $Path $null
	}
	catch
	{
		if ($Path) { Remove-Item -Force -Path $Path -ErrorAction SilentlyContinue }
		Write-Complete $Oid $null "downloading $(Get-LfsObjectUrl $Oid) failed: $($_.Exception.Message)"
	}
}

# the AWS CLI's profile for the upload: none where the environment names the credentials (AWS_PROFILE, or the key
# variables), else b2 where the AWS CLI has such a profile
function Get-LfsUploadProfile
{
	if ($env:AWS_PROFILE -or ($env:AWS_ACCESS_KEY_ID -and $env:AWS_SECRET_ACCESS_KEY)) { return $null }
	$Profiles = @(aws configure list-profiles 2>$null)
	return $Profiles -contains 'b2' ? 'b2' : $null
}

function Send-LfsObject($Request)
{
	$Oid = $Request.oid
	try
	{
		if (Test-LfsObject $Oid)
		{
			Write-LfsProgress $Oid $Request.size
			Write-Complete $Oid $null $null
			return
		}
		if (!(Get-Command aws -ErrorAction SilentlyContinue))
		{
			Write-Complete $Oid $null "uploading needs the AWS CLI and the bucket's key (see scripts/lfs-b2.ps1)"
			return
		}
		foreach ($Variable in (Get-BinaryCacheAwsEnvironment).GetEnumerator())
		{
			if (![Environment]::GetEnvironmentVariable($Variable.Key)) { [Environment]::SetEnvironmentVariable($Variable.Key, $Variable.Value) }
		}
		$Arguments = @('s3', 'cp', '--only-show-errors', $Request.path, "s3://$BinaryCacheBucket/$(Get-LfsObjectKey $Oid)")
		if ($UploadProfile = Get-LfsUploadProfile) { $Arguments += @('--profile', $UploadProfile) }
		$Output = & aws @Arguments 2>&1
		if ($LASTEXITCODE -ne 0)
		{
			Write-Complete $Oid $null "uploading to s3://$BinaryCacheBucket/$(Get-LfsObjectKey $Oid) failed (exit code $LASTEXITCODE): $($Output -join ' ')"
			return
		}
		Write-LfsProgress $Oid $Request.size
		Write-Complete $Oid $null $null
	}
	catch
	{
		Write-Complete $Oid $null "uploading $Oid failed: $($_.Exception.Message)"
	}
}

while ($null -ne ($Line = [Console]::In.ReadLine()))
{
	if (!$Line) { continue }
	$Request = $Line | ConvertFrom-Json
	switch ($Request.event)
	{
		'init' { Write-Event @{} }
		'download' { Receive-LfsObject $Request }
		'upload' { Send-LfsObject $Request }
		'terminate' { exit 0 }
		default { [Console]::Error.WriteLine("lfs-b2: an event it doesn't know: $($Request.event)") }
	}
}
