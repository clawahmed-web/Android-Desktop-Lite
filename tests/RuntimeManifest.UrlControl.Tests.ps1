Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeManifest\RuntimeManifest.psm1'
Import-Module $modulePath -Force

$controlCharacters = @(
    @{ Name = 'carriage return'; Value = [string][char]13 },
    @{ Name = 'line feed'; Value = [string][char]10 },
    @{ Name = 'tab'; Value = [string][char]9 },
    @{ Name = 'delete'; Value = [string][char]127 }
)
$urlFields = @('sourceUrl', 'downloadUrl', 'licenseUrl')
foreach ($field in $urlFields) {
    foreach ($control in $controlCharacters) {
        $candidate = "https://example.invalid/path$($control.Value)segment"
        if (Test-AndroidDesktopLiteManifestHttpsUrl -Value $candidate) {
            throw "$field accepted a $($control.Name) control character."
        }
    }
}
foreach ($candidate in @(
    'https://example.invalid/valid-path',
    'https://example.invalid/path-with-dash',
    'https://example.invalid/path?query=value'
)) {
    if (-not (Test-AndroidDesktopLiteManifestHttpsUrl -Value $candidate)) {
        throw "A valid HTTPS URL was rejected: $candidate"
    }
}
Write-Output 'PASS: URL validator rejects CR, LF, tab, and DEL; valid HTTPS URLs remain accepted.'
