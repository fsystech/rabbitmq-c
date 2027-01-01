# Build the static library on Windows:
#   powershell -ExecutionPolicy Bypass -File build-win.ps1
#
# Example with other folders and extra CMake options:
#   .\build-win.ps1 -InstallDir D:\sdk\rabbitmq-c -CMakeOptions '-DENABLE_SSL_ENGINE_API=OFF'
param(
    [string]$OpenSslDir = "$PSScriptRoot\..\openssl\win64",
    [string]$BuildDir = "$PSScriptRoot\build\win",
    [string]$InstallDir = "",
    [ValidateSet('Release', 'Debug')]
    [string]$Config = 'Release',
    [string]$Generator = 'Visual Studio 18 2026',
    [string[]]$CMakeOptions = @()
)

$ErrorActionPreference = 'Stop'

if (-not $InstallDir) {
    $InstallDir = Join-Path $BuildDir 'install'
}

if (-not (Test-Path "$OpenSslDir\include\openssl\ssl.h")) {
    throw "OpenSSL not found at $OpenSslDir. Set it with -OpenSslDir."
}

# Prefer the CMake that comes with Visual Studio: an older one on PATH may not
# know the newest Visual Studio generator.
$cmake = 'cmake'
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"

if (Test-Path $vswhere) {
    $vsDir = & $vswhere -latest -products * -property installationPath
    $vsCMake = "$vsDir\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"

    if ($vsDir -and (Test-Path $vsCMake)) {
        $cmake = $vsCMake
    }
}

function Invoke-CMake {
    & $cmake @args

    if ($LASTEXITCODE -ne 0) {
        throw "CMake failed with exit code $LASTEXITCODE"
    }
}

$configureArgs = @(
    '-S', $PSScriptRoot,
    '-B', $BuildDir,
    '-G', $Generator,
    '-A', 'x64',
    '-DBUILD_SHARED_LIBS=OFF',
    '-DBUILD_STATIC_LIBS=ON',
    '-DENABLE_SSL_SUPPORT=ON',
    "-DOPENSSL_ROOT_DIR=$((Resolve-Path $OpenSslDir).Path -replace '\\', '/')",
    '-DBUILD_TOOLS=OFF',
    '-DBUILD_EXAMPLES=OFF',
    '-DBUILD_TESTING=OFF'
) + $CMakeOptions

Invoke-CMake @configureArgs
Invoke-CMake --build $BuildDir --config $Config --parallel
Invoke-CMake --install $BuildDir --config $Config --prefix $InstallDir

Write-Host "Installed to $InstallDir"
