Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeManifest\RuntimeManifest.psm1'
$examplePath = Join-Path $PSScriptRoot '..\examples\runtime-manifest.example.json'
Import-Module $modulePath -Force

function Copy-ExampleManifest {
    return (Get-Content -LiteralPath $examplePath -Raw | ConvertFrom-Json -ErrorAction Stop)
}
function Assert-UrlRejected {
    param([Parameter(Mandatory)][string]$Field,[Parameter(Mandatory)][string]$Value)
    $manifest = Copy-ExampleManifest
    $manifest.components[0].$Field = $Value
    $result = Test-AndroidDesktopLiteRuntimeManifest -Manifest $manifest
    if ($result.isValid) { throw "$Field accepted an unsafe control character." }
}
$controlCharacters = @(
    @{ Name = 'carriage return'; Value = [string][char]13 },
    @{ Name = 'line feed'; Value = [string][char]10 },
    @{ Name = 'tab'; Value = [string][char]9 },
    @{ Name = 'delete'; Value = [string][char]127 }
)
foreach ($field in @('sourceUrl', 'downloadUrl', 'licenseUrl')) {
    foreach ($control in $controlCharacters) {
        Assert-UrlRejected -Field $field -Value "https://example.invalid/path$($control.Value)segment"
    }
}
$valid = Test-AndroidDesktopLiteRuntimeManifest -Manifest (Copy-ExampleManifest)
if (-not $valid.isValid -or $valid.componentCount -ne 2) {
    throw "The existing synthetic HTTPS manifest should remain valid: $($valid.errors -join '; ')"
}
Write-Output 'PASS: manifest rejects CR, LF, tab, and DEL in all three URL fields; valid synthetic HTTPS manifest remains accepted.'
