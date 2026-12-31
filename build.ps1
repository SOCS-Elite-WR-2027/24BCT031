# build.ps1 — compiles setup.ps1 into setup-push.exe using ps2exe
$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "           BUILD setup-push.exe" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($scriptDir)) { $scriptDir = (Get-Location).Path }

$src = Join-Path $scriptDir "setup.ps1"
$out = Join-Path $scriptDir "setup-push.exe"

if (-not (Test-Path $src)) { throw "setup.ps1 not found at $src" }

# Install ps2exe if missing
if (-not (Get-Module -ListAvailable -Name ps2exe)) {
    Write-Host "[INFO] Installing ps2exe module ..." -ForegroundColor Cyan
    Install-Module -Name ps2exe -Scope CurrentUser -Force -AllowClobber
}

Import-Module ps2exe -Force

Write-Host "[INFO] Compiling: $src" -ForegroundColor Cyan
Write-Host "[INFO] Output:    $out" -ForegroundColor Cyan

# Note: ps2exe defaults to console EXE; -noConsole would create GUI (no window)
& ps2exe -InputFile $src -OutputFile $out -Verbose

if (-not (Test-Path $out)) { throw "Compilation failed: $out was not produced." }

$size = (Get-Item $out).Length
Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "             BUILD SUCCESS" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host "[SUCCESS] $out ($([math]::Round($size/1KB,1)) KB)" -ForegroundColor Green