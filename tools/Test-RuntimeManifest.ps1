[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ManifestPath
)
$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeManifest\RuntimeManifest.psm1'
Import-Module $modulePath -Force
$absolutePath = [System.IO.Path]::GetFullPath($ManifestPath)
try {
    $manifest = Get-Content -LiteralPath $absolutePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
}
catch {
    Write-Error 'Manifest file could not be read as valid JSON.'
    exit 2
}
$result = Test-AndroidDesktopLiteRuntimeManifest -Manifest $manifest
if (-not $result.isValid) {
    $result.errors | ForEach-Object { Write-Error $_ }
    exit 1
}
Write-Output "PASS: runtime manifest version 1 is valid for $($result.componentCount) components. Validation does not imply license or redistribution approval."
