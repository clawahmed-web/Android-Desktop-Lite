$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$probePath = Join-Path $root 'tools\Get-HostCapabilities.ps1'
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('AndroidDesktopLite-HostReport-' + [guid]::NewGuid().ToString('N'))
[System.IO.Directory]::CreateDirectory($tempRoot) | Out-Null

try {
    $target = Join-Path $tempRoot 'host-capabilities.json'
    [System.IO.File]::WriteAllText($target, 'previous-report', [System.Text.UTF8Encoding]::new($false))
    & $probePath -OutputPath $target | Out-Null
    $report = Get-Content -LiteralPath $target -Raw | ConvertFrom-Json
    if ($report.schemaVersion -ne 1 -or $null -eq $report.host -or $null -eq $report.limitations) {
        throw 'Replacing an existing report must leave a complete versioned JSON report.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup report files must be cleaned after a successful replacement.'
    }

    $newTarget = Join-Path $tempRoot 'first-report.json'
    & $probePath -OutputPath $newTarget | Out-Null
    $newReport = Get-Content -LiteralPath $newTarget -Raw | ConvertFrom-Json
    if ($newReport.schemaVersion -ne 1) {
        throw 'Creating a new report must produce a complete versioned JSON document.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup report files must be cleaned after a new report is created.'
    }

    $lockedTarget = Join-Path $tempRoot 'locked-report.json'
    [System.IO.File]::WriteAllText($lockedTarget, 'preserve-this-report', [System.Text.UTF8Encoding]::new($false))
    $lockStream = [System.IO.File]::Open(
        $lockedTarget,
        [System.IO.FileMode]::Open,
        [System.IO.FileAccess]::ReadWrite,
        [System.IO.FileShare]::None
    )
    $replacementFailed = $false
    try {
        try {
            & $probePath -OutputPath $lockedTarget | Out-Null
        }
        catch {
            $replacementFailed = $true
        }
    }
    finally {
        $lockStream.Dispose()
    }
    if (-not $replacementFailed) {
        throw 'A locked destination must reject replacement instead of reporting success.'
    }
    if ([System.IO.File]::ReadAllText($lockedTarget) -ne 'preserve-this-report') {
        throw 'A failed replacement must preserve the previous report contents.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup files must be cleaned after a failed replacement.'
    }

    $directoryTarget = Join-Path $tempRoot 'existing-directory'
    [System.IO.Directory]::CreateDirectory($directoryTarget) | Out-Null
    $directoryReplacementFailed = $false
    try {
        & $probePath -OutputPath $directoryTarget | Out-Null
    }
    catch {
        $directoryReplacementFailed = $true
    }
    if (-not $directoryReplacementFailed) {
        throw 'A directory destination must reject report-file replacement.'
    }
    if (-not [System.IO.Directory]::Exists($directoryTarget)) {
        throw 'A failed directory-target write must preserve the existing directory.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup files must be cleaned after a directory-target failure.'
    }
    $parentFile = Join-Path $tempRoot 'parent-is-a-file'
    [System.IO.File]::WriteAllText($parentFile, 'preserve-parent-file', [System.Text.UTF8Encoding]::new($false))
    $childTarget = Join-Path $parentFile 'child-report.json'
    $parentCollisionFailed = $false
    try {
        & $probePath -OutputPath $childTarget | Out-Null
    }
    catch {
        $parentCollisionFailed = $true
    }
    if (-not $parentCollisionFailed) {
        throw 'A report path beneath an existing file must fail instead of reporting success.'
    }
    if ([System.IO.File]::ReadAllText($parentFile) -ne 'preserve-parent-file') {
        throw 'A parent-path collision must preserve the existing file contents.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup files must be cleaned after a parent-path collision.'
    }    $invalidNameTarget = Join-Path $tempRoot 'invalid<name>.json'
    $invalidNameFailed = $false
    try {
        & $probePath -OutputPath $invalidNameTarget | Out-Null
    }
    catch {
        $invalidNameFailed = $true
    }
    if (-not $invalidNameFailed) {
        throw 'An output path containing an invalid Windows filename character must fail.'
    }
    if ([System.IO.File]::Exists($invalidNameTarget)) {
        throw 'An invalid output path must not create a report file.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup files must be cleaned after an invalid output path.'
    }


}
finally {
    if ([System.IO.Directory]::Exists($tempRoot)) {
        [System.IO.Directory]::Delete($tempRoot, $true)
    }
}

Write-Output 'PASS: host capability report writes are atomic, preserve locked destinations, and clean temporary files.'
