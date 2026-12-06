[CmdletBinding()]
param([string]$ReportPath)

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$modulePath = Join-Path $root 'src\HostBaseline\HostBaseline.psm1'
Import-Module $modulePath -Force

try {
    if ([string]::IsNullOrWhiteSpace($ReportPath)) {
        Import-Module (Join-Path $root 'src\HostProbe\HostProbe.psm1') -Force
        $report = Get-AndroidDesktopLiteHostCapabilities
    }
    else {
        $absoluteReportPath = [System.IO.Path]::GetFullPath($ReportPath)
        $report = Get-Content -LiteralPath $absoluteReportPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    }
    $result = Get-AndroidDesktopLiteHostBaselineCheck -Report $report
    $result | ConvertTo-Json -Depth 8 -Compress
}
catch {
    [pscustomobject]@{
        status = 'INVALID_INPUT'
        errors = @('Could not read or validate the versioned host capability report.')
    } | ConvertTo-Json -Depth 5 -Compress
    exit 2
}
