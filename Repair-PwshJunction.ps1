param(
    [switch]$WhatIf,
    [string]$LinkPath = 'C:\Program Files\PowerShell\7'
)

$ErrorActionPreference = 'Stop'

$linkPath = $LinkPath
$parentPath = Split-Path -Path $linkPath -Parent

$package = Get-AppxPackage -Name Microsoft.PowerShell
if (-not $package) {
    throw 'Microsoft.PowerShell package was not found.'
}
$targetPath = $package.InstallLocation

$linkItem = Get-Item -LiteralPath $linkPath -Force -ErrorAction SilentlyContinue

if ($linkItem -and $linkItem.LinkType -eq 'Junction' -and $linkItem.Target[0] -eq $targetPath) {
    Write-Host "No change: $linkPath -> $targetPath"
    return
}

if ($linkItem -and $linkItem.LinkType -ne 'Junction') {
    throw "Refusing to replace a non-junction path: $linkPath"
}

if ($WhatIf) {
    Write-Host "Would repoint: $linkPath -> $targetPath"
    return
}

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$needsAdmin = $linkPath.StartsWith($env:ProgramFiles, [System.StringComparison]::OrdinalIgnoreCase)

if ($needsAdmin -and -not $isAdmin) {
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -LinkPath `"$linkPath`""
    $process = Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList $arguments
    exit $process.ExitCode
}

if (-not (Test-Path -LiteralPath $parentPath)) {
    New-Item -ItemType Directory -Path $parentPath | Out-Null
}

if ($linkItem) {
    [System.IO.Directory]::Delete($linkPath, $false)
}

New-Item -ItemType Junction -Path $linkPath -Target $targetPath | Out-Null

Write-Host "Repointed: $linkPath -> $targetPath"
