# Existing Runtime Manifest contract tests plus bounded-size and URI safety regressions.
$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeManifest\RuntimeManifest.psm1'
$schemaPath = Join-Path $PSScriptRoot '..\docs\schemas\runtime-manifest.schema.json'
$examplePath = Join-Path $PSScriptRoot '..\examples\runtime-manifest.example.json'
Import-Module $modulePath -Force

$schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json -ErrorAction Stop
if ($schema.properties.components.maxItems -ne 128) {
    throw 'Runtime manifest schema must cap components at 128.'
}
$example = Get-Content -LiteralPath $examplePath -Raw | ConvertFrom-Json -ErrorAction Stop
$valid = Test-AndroidDesktopLiteRuntimeManifest -Manifest $example
if (-not $valid.isValid -or $valid.componentCount -ne 2) {
    throw "Synthetic example failed: $($valid.errors -join '; ')"
}
function Copy-Manifest {
    param([Parameter(Mandatory)][object]$Manifest)
    return ($Manifest | ConvertTo-Json -Depth 20 | ConvertFrom-Json)
}
function Assert-InvalidManifest {
    param([Parameter(Mandatory)][object]$Manifest,[Parameter(Mandatory)][string]$Case)
    $result = Test-AndroidDesktopLiteRuntimeManifest -Manifest $Manifest
    if ($result.isValid) { throw "Invalid manifest was accepted: $Case" }
}
$bad = Copy-Manifest $example
$bad.components[0].sourceUrl = 'https://user:pass@example.invalid/source'
Assert-InvalidManifest $bad 'URI user information'
$bad = Copy-Manifest $example
$bad.components[0].downloadUrl = 'https://example.invalid/package#payload'
Assert-InvalidManifest $bad 'URI fragment'
$bad = Copy-Manifest $example
$bad.components[0].licenseUrl = 'https://example.invalid/%ZZ'
Assert-InvalidManifest $bad 'malformed URI escape'
$good = Copy-Manifest $example
$good.components[0].sourceUrl = 'https://example.invalid/source?channel=stable&arch=x86_64'
if (-not (Test-AndroidDesktopLiteRuntimeManifest -Manifest $good).isValid) {
    throw 'Valid HTTPS query parameters must remain accepted.'
}
$large = Copy-Manifest $example
$seed = $large.components[0]
$large.components = @($seed)
for ($index = 1; $index -lt 129; $index++) {
    $large.components += (Copy-Manifest $example).components[0]
}
$largeResult = Test-AndroidDesktopLiteRuntimeManifest -Manifest $large
if ($largeResult.isValid -or $largeResult.componentCount -ne 129 -or
    -not ($largeResult.errors -contains 'components must not contain more than 128 entries.')) {
    throw 'A 129-component manifest must be rejected by the component budget.'
}
Write-Output 'PASS: bounded component count and strict HTTPS provenance URL policy.'
