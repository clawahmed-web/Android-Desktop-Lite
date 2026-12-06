[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$InputPath,
    [string]$OutputPath
)

$ErrorActionPreference = 'Stop'

function Assert-AndroidDesktopLiteLocalDrivePath {
    param([string]$Path)
    $root = [System.IO.Path]::GetPathRoot($Path)
    if ([string]::IsNullOrWhiteSpace($root) -or $root.StartsWith('\\', [StringComparison]::Ordinal) -or $root -notmatch '^[A-Za-z]:\\$') {
        throw 'Only local drive paths are accepted.'
    }
    $drive = [System.IO.DriveInfo]::new($root)
    if ($drive.DriveType -notin @([System.IO.DriveType]::Fixed, [System.IO.DriveType]::Removable, [System.IO.DriveType]::Ram, [System.IO.DriveType]::CDRom)) {
        throw 'Only local drives are accepted.'
    }
}
$modulePath = Join-Path $PSScriptRoot '..\src\SafeDiagnostics\SafeDiagnosticReport.psm1'
$schemaPath = Join-Path $PSScriptRoot '..\docs\schemas\safe-diagnostic-report.schema.json'
Import-Module $modulePath -Force

try {
    $absoluteInputPath = [System.IO.Path]::GetFullPath($InputPath)
    Assert-AndroidDesktopLiteLocalDrivePath $absoluteInputPath
    $source = Get-Content -LiteralPath $absoluteInputPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    $schema = Get-Content -LiteralPath $schemaPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    if ($schema.properties.reportVersion.const -ne 1) { throw 'Safe report schema is unsupported.' }
    $safeReport = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $source
    $json = $safeReport | ConvertTo-Json -Depth 10
    if (-not [string]::IsNullOrWhiteSpace($OutputPath)) {
        $absoluteOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
        Assert-AndroidDesktopLiteLocalDrivePath $absoluteOutputPath
        if ([string]::Equals($absoluteInputPath, $absoluteOutputPath, [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Input and output paths must differ.'
        }
        [System.IO.File]::WriteAllText($absoluteOutputPath, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
    }
}
catch {
    [pscustomobject]@{
        status = 'INVALID_INPUT'
        errors = @('Could not read or safely convert the local host report.')
    } | ConvertTo-Json -Depth 5 -Compress
    exit 2
}

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $json
}
else {
    [pscustomobject]@{
        status = 'PASS'
        reportVersion = 1
        unknownFieldCount = @($safeReport.unknownFields).Count
    } | ConvertTo-Json -Depth 5 -Compress
}
