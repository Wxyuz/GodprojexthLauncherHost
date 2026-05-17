param(
    [Parameter(Mandatory=$true)]
    [string]$ZipUrl,

    [Parameter(Mandatory=$false)]
    [string]$Sha256 = "",

    [Parameter(Mandatory=$false)]
    [string]$InstallDir = "$env:LOCALAPPDATA\FreedxmLauncher"
)

$ErrorActionPreference = "Stop"

Write-Host "Freedxm Launcher Installer" -ForegroundColor Cyan
Write-Host "Downloading package..." -ForegroundColor Cyan

$tempRoot = Join-Path $env:TEMP "FreedxmLauncherInstall"
$tempZip  = Join-Path $tempRoot "FreedxmLauncher.zip"

if (Test-Path $tempRoot) {
    Remove-Item $tempRoot -Recurse -Force
}

New-Item -ItemType Directory -Path $tempRoot | Out-Null

Invoke-WebRequest -Uri $ZipUrl -OutFile $tempZip

if ($Sha256 -and $Sha256.Trim().Length -gt 0) {
    Write-Host "Checking SHA256..." -ForegroundColor Cyan
    $actualHash = (Get-FileHash $tempZip -Algorithm SHA256).Hash.ToUpperInvariant()
    $expectedHash = $Sha256.Trim().ToUpperInvariant()

    if ($actualHash -ne $expectedHash) {
        Write-Host "Expected: $expectedHash" -ForegroundColor Red
        Write-Host "Actual:   $actualHash" -ForegroundColor Red
        throw "SHA256 mismatch. File may be changed or corrupted."
    }
}

Write-Host "Installing to $InstallDir ..." -ForegroundColor Cyan

if (Test-Path $InstallDir) {
    Remove-Item $InstallDir -Recurse -Force
}

New-Item -ItemType Directory -Path $InstallDir | Out-Null
Expand-Archive -Path $tempZip -DestinationPath $InstallDir -Force

$exe = Get-ChildItem -Path $InstallDir -Filter "FreedxmLauncher.exe" -Recurse -File | Select-Object -First 1
$bat = Get-ChildItem -Path $InstallDir -Filter "run.bat" -Recurse -File | Select-Object -First 1

if ($exe) {
    Write-Host "Starting FreedxmLauncher.exe ..." -ForegroundColor Green
    Start-Process -FilePath $exe.FullName
}
elseif ($bat) {
    Write-Host "Starting run.bat ..." -ForegroundColor Green
    Start-Process -FilePath $bat.FullName -WorkingDirectory $bat.DirectoryName
}
else {
    Write-Host "Installed, but no FreedxmLauncher.exe or run.bat was found." -ForegroundColor Yellow
    Write-Host "Open folder: $InstallDir" -ForegroundColor Yellow
    Start-Process explorer.exe $InstallDir
}

Write-Host "Done." -ForegroundColor Green
