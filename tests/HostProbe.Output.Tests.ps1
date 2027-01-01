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

    $nestedDirectory = Join-Path (Join-Path $tempRoot 'new-parent') 'reports'
    $nestedTarget = Join-Path $nestedDirectory 'nested-report.json'
    & $probePath -OutputPath $nestedTarget | Out-Null
    if (-not [System.IO.Directory]::Exists($nestedDirectory)) {
        throw 'A missing parent directory must be created for a report output path.'
    }
    $nestedReport = Get-Content -LiteralPath $nestedTarget -Raw | ConvertFrom-Json
    if ($nestedReport.schemaVersion -ne 1 -or $null -eq $nestedReport.host) {
        throw 'A report written beneath newly created parent directories must be complete JSON.'
    }
    if (@(Get-ChildItem -LiteralPath $nestedDirectory -Filter '*.tmp' -File).Count -ne 0 -or @(Get-ChildItem -LiteralPath $nestedDirectory -Filter '*.bak' -File).Count -ne 0) {
        throw 'Temporary and backup files must be cleaned after nested report creation.'
    }

    $unicodeDirectory = Join-Path $tempRoot 'reports-café'
    $unicodeTarget = Join-Path $unicodeDirectory 'résumé-report.json'
    & $probePath -OutputPath $unicodeTarget | Out-Null
    if (-not [System.IO.File]::Exists($unicodeTarget)) {
        throw 'A report path containing Unicode directory and file names must be created.'
    }
    $unicodeReport = Get-Content -LiteralPath $unicodeTarget -Raw | ConvertFrom-Json
    if ($unicodeReport.schemaVersion -ne 1 -or $null -eq $unicodeReport.host -or $null -eq $unicodeReport.limitations) {
        throw 'A Unicode report path must contain complete versioned JSON.'
    }
    if (@(Get-ChildItem -LiteralPath $unicodeDirectory -Filter '*.tmp' -File -Force).Count -ne 0 -or @(Get-ChildItem -LiteralPath $unicodeDirectory -Filter '*.bak' -File -Force).Count -ne 0) {
        throw 'Unicode report output must clean temporary and backup files.'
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
    }
    $nestedConcurrentDirectory = Join-Path (Join-Path $tempRoot 'parallel-parent') 'reports'
    $nestedConcurrentTarget = Join-Path $nestedConcurrentDirectory 'parallel-report.json'
    $nestedWriters = @(
        Start-Job -ScriptBlock { $ErrorActionPreference = 'Stop'; & $using:probePath -OutputPath $using:nestedConcurrentTarget | Out-Null; 'SUCCESS' }
        Start-Job -ScriptBlock { $ErrorActionPreference = 'Stop'; & $using:probePath -OutputPath $using:nestedConcurrentTarget | Out-Null; 'SUCCESS' }
    )
    try {
        $nestedWriters | Wait-Job -Timeout 60 | Out-Null
        if (@($nestedWriters | Where-Object State -eq 'Running').Count -ne 0) {
            throw 'Concurrent writers must finish while creating the same missing parent directory.'
        }
        $nestedResults = @($nestedWriters | Receive-Job -ErrorAction SilentlyContinue)
        if (@($nestedResults | Where-Object { $_ -eq 'SUCCESS' }).Count -lt 1) {
            throw 'At least one concurrent nested-directory report writer must succeed without an error.'
        }
    }
    finally {
        $nestedWriters | Stop-Job -ErrorAction SilentlyContinue
        $nestedWriters | Remove-Job -Force -ErrorAction SilentlyContinue
    }
    if (-not [System.IO.Directory]::Exists($nestedConcurrentDirectory)) {
        throw 'Concurrent report writers must safely create the same missing parent directory.'
    }
    $nestedConcurrentReport = Get-Content -LiteralPath $nestedConcurrentTarget -Raw | ConvertFrom-Json
    if ($nestedConcurrentReport.schemaVersion -ne 1 -or $null -eq $nestedConcurrentReport.host -or $null -eq $nestedConcurrentReport.limitations) {
        throw 'Concurrent nested-directory writes must leave one complete versioned JSON report.'
    }
    if (@(Get-ChildItem -LiteralPath $nestedConcurrentDirectory -Filter '*.tmp' -File -Force).Count -ne 0 -or @(Get-ChildItem -LiteralPath $nestedConcurrentDirectory -Filter '*.bak' -File -Force).Count -ne 0) {
        throw 'Concurrent nested-directory writers must clean all temporary and backup files.'
    }

    $concurrentTarget = Join-Path $tempRoot 'concurrent-report.json'
    [System.IO.File]::WriteAllText($concurrentTarget, 'initial-report', [System.Text.UTF8Encoding]::new($false))
    $writers = @(
        Start-Job -ScriptBlock { $ErrorActionPreference = 'Stop'; & $using:probePath -OutputPath $using:concurrentTarget | Out-Null; 'SUCCESS' }
        Start-Job -ScriptBlock { $ErrorActionPreference = 'Stop'; & $using:probePath -OutputPath $using:concurrentTarget | Out-Null; 'SUCCESS' }
    )
    try {
        $writers | Wait-Job -Timeout 60 | Out-Null
        if (@($writers | Where-Object State -eq 'Running').Count -ne 0) {
            throw 'Concurrent report writers must finish within the bounded test timeout.'
        }
        $writerResults = @($writers | Receive-Job -ErrorAction SilentlyContinue)
        if (@($writerResults | Where-Object { $_ -eq 'SUCCESS' }).Count -lt 1) {
            throw 'At least one concurrent atomic report writer must succeed without an error.'
        }
    }
    finally {
        $writers | Stop-Job -ErrorAction SilentlyContinue
        $writers | Remove-Job -Force -ErrorAction SilentlyContinue
    }
    $concurrentReport = Get-Content -LiteralPath $concurrentTarget -Raw | ConvertFrom-Json
    if ($concurrentReport.schemaVersion -ne 1 -or $null -eq $concurrentReport.host -or $null -eq $concurrentReport.limitations) {
        throw 'Concurrent writes must leave one complete versioned JSON report, never partial contents.'
    }
    if (@(Get-ChildItem -LiteralPath $tempRoot -Filter '*.tmp' -File -Force).Count -ne 0 -or @(Get-ChildItem -LiteralPath $tempRoot -Filter '*.bak' -File -Force).Count -ne 0) {
        throw 'Concurrent report writers must clean all temporary and backup files.'
    }
}
finally {
    if ([System.IO.Directory]::Exists($tempRoot)) {
        [System.IO.Directory]::Delete($tempRoot, $true)
    }
}

Write-Output 'PASS: host capability report writes are atomic, preserve locked destinations, and clean temporary files.'
