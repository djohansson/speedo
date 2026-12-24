function Install-AptPackage
{
	param([Parameter(Mandatory = $True, Position = 0)] [string] $packageName)

	Write-Host "Installing $packageName..."
	if (dpkg -s $packageName)
	{
		Write-Host "$packageName is already installed."
	}
	else
	{
		sudo apt -y install $packageName
		if ($LASTEXITCODE -ne 0) { throw "apt install $packageName failed with exit code $LASTEXITCODE" }
		Write-Host "$packageName is installed."
	}
}

# whether the cmake on the path is new enough for the presets: its FASTBuild generator (the version Windows' setup asks for)
function Test-CMakeVersion
{
	$CMake = Get-Command "cmake" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
	[bool] ($CMake -and "$(& $CMake --version)" -match 'cmake version (\d+\.\d+\.\d+)' -and [version] $Matches[1] -ge [version] '4.2.3')
}

# CMake: the distribution's where that is new enough (Ubuntu 26.04's), else Kitware's own, from its apt repository for
# Ubuntu's LTS releases (24.04's is 3.28). A newer one doesn't change the packages' hashes: vcpkg builds with the version
# it pins (--x-abi-tools-use-exact-versions, see setup.ps1)
function Install-CMake
{
	if (Test-CMakeVersion)
	{
		Write-Host "cmake is already installed."
		return
	}
	Install-AptPackage cmake
	if (Test-CMakeVersion) { return }

	$Codename = lsb_release -cs
	$Repository = 'https://apt.kitware.com/ubuntu/'
	Write-Host "The distribution's CMake is older than 4.2.3: installing Kitware's..."
	curl -fsSL -o /dev/null "${Repository}dists/$Codename/Release"
	if ($LASTEXITCODE -ne 0) { throw "CMake 4.2.3 or newer is needed, and Kitware's apt repository has none for '$Codename': install it by hand (https://cmake.org/download) and run setup again" }
	# the key by hand the first time, then by its package, which follows the key when it changes
	$Keyring = '/usr/share/keyrings/kitware-archive-keyring.gpg'
	if (-not (Test-Path $Keyring))
	{
		$Key = New-TemporaryFile
		curl -fsSL -o $Key 'https://apt.kitware.com/keys/kitware-archive-latest.asc'
		if ($LASTEXITCODE -ne 0) { throw "downloading the key of Kitware's apt repository failed with exit code $LASTEXITCODE" }
		sudo gpg --batch --yes --dearmor -o $Keyring $Key
		if ($LASTEXITCODE -ne 0) { throw "installing the key of Kitware's apt repository failed with exit code $LASTEXITCODE" }
		Remove-Item $Key
	}
	"deb [signed-by=$Keyring] $Repository $Codename main" | sudo tee /etc/apt/sources.list.d/kitware.list | Out-Null
	sudo apt-get update
	if ($LASTEXITCODE -ne 0) { throw "apt-get update failed with exit code $LASTEXITCODE" }
	sudo apt-get -y install kitware-archive-keyring cmake
	if ($LASTEXITCODE -ne 0) { throw "installing Kitware's cmake failed with exit code $LASTEXITCODE" }
	if (-not (Test-CMakeVersion)) { throw "the cmake on the path ($((Get-Command cmake).Source)) is still older than 4.2.3" }
	Write-Host "cmake is installed."
}
