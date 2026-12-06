[CmdletBinding()]
param(
    [string]$InventoryPath = (Join-Path $PSScriptRoot '..\runtime-components.json')
)

$modulePath = Join-Path $PSScriptRoot '..\src\LicenseInventory\LicenseInventory.psm1'
Import-Module $modulePath -Force

$absoluteInventoryPath = [System.IO.Path]::GetFullPath($InventoryPath)
try {
    $inventory = Get-Content -LiteralPath $absoluteInventoryPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
}
catch {
    Write-Error "Could not read a valid JSON inventory at '$absoluteInventoryPath': $($_.Exception.Message)"
    exit 2
}

$result = Test-AndroidDesktopLiteLicenseInventory -Inventory $inventory
if (-not $result.isValid) {
    $result.errors | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Output "PASS: inventory structure is valid for $($result.componentCount) components; no license approval is implied."