[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ReportPath,
    [string]$SchemaPath = (Join-Path $PSScriptRoot '..\docs\schemas\host-capabilities.schema.json')
)

$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\HostProbe\HostCapabilitiesValidator.psm1'
Import-Module $modulePath -Force

try {
    $absoluteReportPath = [System.IO.Path]::GetFullPath($ReportPath)
    $report = Get-Content -LiteralPath $absoluteReportPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    $schema = Get-Content -LiteralPath $SchemaPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
}
catch {
    [pscustomobject]@{
        status = 'INVALID_INPUT'
        errors = @('Could not read a valid report and schema JSON file.')
    } | ConvertTo-Json -Depth 5 -Compress
    exit 2
}

$result = Test-AndroidDesktopLiteHostCapabilities -Report $report -Schema $schema
if (-not $result.isValid) {
    [pscustomobject]@{
        status = 'FAIL'
        schemaVersion = $result.schemaVersion
        errors = @($result.errors)
    } | ConvertTo-Json -Depth 5 -Compress
    exit 1
}

[pscustomobject]@{
    status = 'PASS'
    schemaVersion = $result.schemaVersion
    errors = @()
} | ConvertTo-Json -Depth 5 -Compress
