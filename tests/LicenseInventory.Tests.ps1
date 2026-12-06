$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\LicenseInventory\LicenseInventory.psm1'
$inventoryPath = Join-Path $PSScriptRoot '..\runtime-components.json'
$schemaPath = Join-Path $PSScriptRoot '..\docs\schemas\runtime-components.schema.json'
Import-Module $modulePath -Force

function Assert-True {
    param([bool]$Value, [string]$Message)
    if (-not $Value) { throw $Message }
}

$inventory = Get-Content -LiteralPath $inventoryPath -Raw | ConvertFrom-Json
$schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json
$actualResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $inventory
Assert-True $actualResult.isValid 'The checked-in candidate inventory must be structurally valid.'
Assert-True ($actualResult.componentCount -eq 4) 'Expected all four reviewed runtime candidates.'
Assert-True (@($inventory.components | Where-Object redistributionStatus -eq 'approved').Count -eq 0) 'No candidate is approved for redistribution.'
Assert-True ($schema.properties.components.items.required.Count -eq 10) 'The schema must declare all ten required component fields.'

$sample = [pscustomobject]@{
    formatVersion = 1
    components = @(
        [pscustomobject]@{
            id = 'test-candidate'
            name = 'Test candidate'
            version = '1.0'
            sourceUrl = 'https://example.org/source'
            licenseId = 'Apache-2.0'
            licenseFile = 'https://example.org/LICENSE'
            licenseReviewStatus = 'in-progress'
            redistributionStatus = 'evaluation-only'
            proprietaryComponentsUnresolved = $true
            evidenceNotes = 'Fixture only.'
        }
    )
}
$validResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $sample
Assert-True $validResult.isValid 'A complete evaluation-only fixture should be valid.'

$missingSource = $sample | ConvertTo-Json -Depth 6 | ConvertFrom-Json
$missingSource.components[0].sourceUrl = ''
$missingSourceResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $missingSource
Assert-True (-not $missingSourceResult.isValid) 'Missing source URL must fail validation.'

$missingProperty = [pscustomobject]@{
    formatVersion = 1
    components = @([pscustomobject]@{ id = 'incomplete'; name = 'Incomplete candidate' })
}
$missingPropertyResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $missingProperty
Assert-True (-not $missingPropertyResult.isValid) 'Absent component properties must fail without throwing.'

$insecureSource = $sample | ConvertTo-Json -Depth 6 | ConvertFrom-Json
$insecureSource.components[0].sourceUrl = 'http://example.org/source'
$insecureSourceResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $insecureSource
Assert-True (-not $insecureSourceResult.isValid) 'Non-HTTPS provenance must fail validation.'

$unsafeApproval = $sample | ConvertTo-Json -Depth 6 | ConvertFrom-Json
$unsafeApproval.components[0].licenseReviewStatus = 'approved'
$unsafeApproval.components[0].redistributionStatus = 'approved'
$unsafeApprovalResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $unsafeApproval
Assert-True (-not $unsafeApprovalResult.isValid) 'Unresolved proprietary parts must block redistribution approval.'

$duplicateIds = $sample | ConvertTo-Json -Depth 6 | ConvertFrom-Json
$duplicateIds.components += $duplicateIds.components[0]
$duplicateResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $duplicateIds
Assert-True (-not $duplicateResult.isValid) 'Duplicate component IDs must fail validation.'

Write-Output 'PASS: license inventory fields, schema, HTTPS provenance, duplicate IDs, and redistribution guard.'