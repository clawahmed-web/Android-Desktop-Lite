$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeManifest\RuntimeManifest.psm1'
$schemaPath = Join-Path $PSScriptRoot '..\docs\schemas\runtime-manifest.schema.json'
$examplePath = Join-Path $PSScriptRoot '..\examples\runtime-manifest.example.json'
Import-Module $modulePath -Force

$schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json -ErrorAction Stop
$schemaComponent = $schema.'$defs'.component
if ($schema.'$schema' -ne 'https://json-schema.org/draft/2020-12/schema' -or
    $schema.additionalProperties -ne $false -or
    $schema.properties.formatVersion.type -ne 'integer' -or
    $schema.properties.formatVersion.const -ne 1 -or
    $schemaComponent.properties.licenseId -eq $null -or
    $schemaComponent.properties.licenseUrl -eq $null -or
    $schemaComponent.properties.redistributionStatus -ne $null -or
    $schemaComponent.properties.licenseReviewStatus -ne $null -or
    $schemaComponent.allOf.Count -ne 2 -or
    $schemaComponent.allOf[0].then.properties.sha256.pattern -ne '^0{64}$' -or
    $schemaComponent.allOf[1].then.properties.sha256.not.pattern -ne '^0{64}$' -or
    $schema.properties.components.maxItems -ne 128) {
    throw 'Runtime manifest schema must pin version 1, cap components at 128 and keep license approval outside the artifact manifest.'
}
$example = Get-Content -LiteralPath $examplePath -Raw | ConvertFrom-Json -ErrorAction Stop
$valid = Test-AndroidDesktopLiteRuntimeManifest -Manifest $example
if (-not $valid.isValid -or $valid.componentCount -ne 2) {
    throw "Synthetic guest/backend example did not validate: $($valid.errors -join '; ')"
}
if ($example.components[0].componentType -ne 'guest' -or
    $example.components[1].componentType -ne 'backend' -or
    -not $example.components[0].exampleOnly -or
    $example.components[0].licenseId -ne 'EXAMPLE-NOT-A-LICENSE') {
    throw 'Example must distinguish synthetic guest/backend components and include references without approval.'
}

$single = $example | ConvertTo-Json -Depth 20 | ConvertFrom-Json
$single.components = @($single.components[0])
$single.components[0].PSObject.Properties.Remove('requiresComponentIds')
$singleResult = Test-AndroidDesktopLiteRuntimeManifest -Manifest $single
if (-not $singleResult.isValid) {
    throw "A single guest component manifest should validate: $($singleResult.errors -join '; ')"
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

$bad = Copy-Manifest $example; $bad.formatVersion = 2; Assert-InvalidManifest $bad 'unsupported version'
$bad = Copy-Manifest $example; $bad.components[0].sha256 = 'xyz'; Assert-InvalidManifest $bad 'malformed hash'
$bad = Copy-Manifest $example; $bad.components[0].version = 'latest'; Assert-InvalidManifest $bad 'unpinned version'
$bad = Copy-Manifest $example; $bad.components[0].exampleOnly = $false; Assert-InvalidManifest $bad 'synthetic URL in live component'
$bad = Copy-Manifest $example; $bad.components[0].exampleOnly = $false; $bad.components[0].sha256 = '0000000000000000000000000000000000000000000000000000000000000000'; Assert-InvalidManifest $bad 'example digest in live component'
$bad = Copy-Manifest $example; $bad.components[0].PSObject.Properties.Remove('version'); Assert-InvalidManifest $bad 'missing field'
$bad = Copy-Manifest $example; $bad.components[0].sourceUrl = 'http://example.invalid/source'; Assert-InvalidManifest $bad 'non-HTTPS source'
$bad = Copy-Manifest $example; $bad.components[0].sourceUrl = 'https://user:pass@example.invalid/source'; Assert-InvalidManifest $bad 'URI user information'
$bad = Copy-Manifest $example; $bad.components[0].downloadUrl = 'https://example.invalid/package#payload'; Assert-InvalidManifest $bad 'URI fragment'
$bad = Copy-Manifest $example; $bad.components[0].licenseUrl = 'https://example.invalid/%ZZ'; Assert-InvalidManifest $bad 'malformed URI escape'
$good = Copy-Manifest $example; $good.components[0].sourceUrl = 'https://example.invalid/source?channel=stable&arch=x86_64'
if (-not (Test-AndroidDesktopLiteRuntimeManifest -Manifest $good).isValid) {
    throw 'A well-formed HTTPS URI with query parameters should remain valid.'
}
$bad = Copy-Manifest $example; $bad.components[0].licenseUrl = 'file:///license.txt'; Assert-InvalidManifest $bad 'non-HTTPS license reference'
$bad = Copy-Manifest $example; $bad.components[0].architecture = 'mips'; Assert-InvalidManifest $bad 'unsupported architecture'
$bad = Copy-Manifest $example; $bad.components[1].id = $bad.components[0].id; Assert-InvalidManifest $bad 'duplicate component ID'
$bad = Copy-Manifest $example; $bad.components[0].requiresComponentIds = @('missing-backend'); Assert-InvalidManifest $bad 'unresolved dependency'
$bad = Copy-Manifest $example; $bad.components[0] | Add-Member -NotePropertyName redistributionStatus -NotePropertyValue 'approved'; Assert-InvalidManifest $bad 'approval must stay in license inventory'
$bad = Copy-Manifest $example; $bad.components[0] | Add-Member -NotePropertyName unexpected -NotePropertyValue 'value'; Assert-InvalidManifest $bad 'unknown property'
$bad = Copy-Manifest $example; foreach ($component in $bad.components) { $component.componentType = 'backend' }; Assert-InvalidManifest $bad 'backend-only manifest'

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

$toolPath = Join-Path $PSScriptRoot '..\tools\Test-RuntimeManifest.ps1'
$toolOutput = & pwsh -NoLogo -NoProfile -File $toolPath -ManifestPath $examplePath
if ($LASTEXITCODE -ne 0 -or ($toolOutput -join ' ') -notmatch 'does not imply license or redistribution approval') {
    throw 'Runtime manifest CLI did not validate the synthetic example safely.'
}

Write-Output 'PASS: runtime manifest schema and sample, component budget, pinned version, HTTPS URI policy, SHA-256, architecture, dependencies, approval separation, guest/backend distinction, and CLI.'
