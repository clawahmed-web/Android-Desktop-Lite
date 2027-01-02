$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\HostProbe\AtomicReportPublisher.psm1'
Import-Module $modulePath -Force
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('AndroidDesktopLite-PublishRetry-' + [guid]::NewGuid().ToString('N'))
[System.IO.Directory]::CreateDirectory($tempRoot) | Out-Null

try {
    $temporary = Join-Path $tempRoot 'pending.tmp'
    $destination = Join-Path $tempRoot 'report.json'
    $backup = Join-Path $tempRoot 'report.bak'
    [System.IO.File]::WriteAllText($temporary, 'new-report')
    [System.IO.File]::WriteAllText($destination, 'preserve-existing-report')

    $script:attempts = 0
    $alwaysLocked = {
        param($temporaryPath, $destinationPath, $backupPath)
        $script:attempts++
        throw [System.IO.IOException]::new('injected persistent sharing violation')
    }
    $failedAsExpected = $false
    try {
        Invoke-AtomicReportPublication -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish $alwaysLocked -MaxAttempts 4 -RetryDelayMilliseconds 0
    }
    catch [System.IO.IOException] {
        $failedAsExpected = $true
    }
    if (-not $failedAsExpected -or $script:attempts -ne 4) {
        throw 'Persistent IOException must exhaust exactly four publication attempts.'
    }
    if ([System.IO.File]::ReadAllText($destination) -ne 'preserve-existing-report') {
        throw 'Exhausted publication retries must preserve the previous destination.'
    }

    $script:attempts = 0
    $succeedsThirdTime = {
        param($temporaryPath, $destinationPath, $backupPath)
        $script:attempts++
        if ($script:attempts -lt 3) {
            throw [System.IO.IOException]::new('injected transient sharing violation')
        }
    }
    Invoke-AtomicReportPublication -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish $succeedsThirdTime -MaxAttempts 4 -RetryDelayMilliseconds 0
    if ($script:attempts -ne 3) {
        throw 'Transient publication errors must stop retrying immediately after success.'
    }

    $script:attempts = 0
    $nonIoFailure = { throw [System.InvalidOperationException]::new('not retryable') }
    $nonIoFailed = $false
    try {
        Invoke-AtomicReportPublication -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish $nonIoFailure -MaxAttempts 4 -RetryDelayMilliseconds 0
    }
    catch [System.InvalidOperationException] {
        $nonIoFailed = $true
    }
    if (-not $nonIoFailed) {
        throw 'Non-IOException failures must propagate immediately.'
    }
    $script:attempts = 0
    $singleAttempt = {
        param($temporaryPath, $destinationPath, $backupPath)
        $script:attempts++
        throw [System.IO.IOException]::new('injected one-attempt failure')
    }
    $singleAttemptFailed = $false
    try {
        Invoke-AtomicReportPublication -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish $singleAttempt -MaxAttempts 1 -RetryDelayMilliseconds 0
    }
    catch [System.IO.IOException] {
        $singleAttemptFailed = $true
    }
    if (-not $singleAttemptFailed -or $script:attempts -ne 1) {
        throw 'A one-attempt retry budget must invoke the publisher exactly once.'
    }


    [System.IO.File]::WriteAllText($temporary, 'temporary-for-cleanup-test')
    [System.IO.File]::WriteAllText($backup, 'backup-for-cleanup-test')
    $script:cleanupAttempts = @()
    $deleteWithFirstFailure = {
        param($path)
        $script:cleanupAttempts += $path
        if ($path -eq $temporary) {
            throw [System.UnauthorizedAccessException]::new('injected temporary cleanup failure')
        }
        [System.IO.File]::Delete($path)
    }
    $primaryFailurePreserved = $false
    try {
        Invoke-AtomicReportPublicationWithCleanup -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish {
            throw [System.IO.IOException]::new('primary publication failure')
        } -DeleteFile $deleteWithFirstFailure
    }
    catch [System.IO.IOException] {
        $primaryFailurePreserved = $_.Exception.Message -eq 'primary publication failure'
    }
    if (-not $primaryFailurePreserved) {
        throw 'A cleanup failure must not mask the original publication exception.'
    }
    if ($script:cleanupAttempts.Count -ne 2 -or [System.IO.File]::Exists($backup)) {
        throw 'Cleanup must attempt both artifacts even when the first deletion fails.'
    }

    [System.IO.File]::WriteAllText($temporary, 'temporary-for-cleanup-only-test')
    [System.IO.File]::WriteAllText($backup, 'backup-for-cleanup-only-test')
    $script:cleanupAttempts = @()
    $cleanupFailureSurfaced = $false
    try {
        Invoke-AtomicReportPublicationWithCleanup -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish {
            # Simulate a successful publication callback that leaves cleanup artifacts.
        } -DeleteFile $deleteWithFirstFailure
    }
    catch [System.UnauthorizedAccessException] {
        $cleanupFailureSurfaced = $_.Exception.Message -eq 'injected temporary cleanup failure'
    }
    if (-not $cleanupFailureSurfaced -or $script:cleanupAttempts.Count -ne 2) {
        throw 'Cleanup-only failure must be reported after both artifacts are attempted.'
    }


    [System.IO.File]::WriteAllText($destination, 'preserve-before-write-failure')
    if ([System.IO.File]::Exists($temporary)) { [System.IO.File]::Delete($temporary) }
    if ([System.IO.File]::Exists($backup)) { [System.IO.File]::Delete($backup) }
    $writeFailurePreserved = $false
    try {
        Invoke-AtomicReportPublicationWithCleanup -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish {
            param($temporaryPath, $destinationPath, $backupPath)
            [System.IO.File]::WriteAllText($temporaryPath, 'partial-report')
            throw [System.IO.IOException]::new('injected report write failure')
        }
    }
    catch [System.IO.IOException] {
        $writeFailurePreserved = $_.Exception.Message -eq 'injected report write failure'
    }
    if (-not $writeFailurePreserved) {
        throw 'A report write failure must remain the primary surfaced exception.'
    }
    if ([System.IO.File]::ReadAllText($destination) -ne 'preserve-before-write-failure') {
        throw 'A report write failure must not change the previous destination.'
    }
    if ([System.IO.File]::Exists($temporary) -or [System.IO.File]::Exists($backup)) {
        throw 'Partial temporary and backup artifacts must be cleaned after a write failure.'
    }

    # Successful publication must remain committed even if backup cleanup fails.
    [System.IO.File]::WriteAllText($temporary, 'pending-new-report')
    [System.IO.File]::WriteAllText($backup, 'previous-report-backup')
    $script:cleanupAttempts = @()
    $deleteBackupFailure = {
        param($path)
        $script:cleanupAttempts += $path
        if ($path -eq $backup) {
            throw [System.UnauthorizedAccessException]::new('injected backup cleanup failure')
        }
        [System.IO.File]::Delete($path)
    }
    $backupCleanupFailureSurfaced = $false
    try {
        Invoke-AtomicReportPublicationWithCleanup -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish {
            param($temporaryPath, $destinationPath, $backupPath)
            [System.IO.File]::WriteAllText($destinationPath, 'newly-published-report')
            [System.IO.File]::WriteAllText($backupPath, 'previous-report-backup')
        } -DeleteFile $deleteBackupFailure
    }
    catch [System.UnauthorizedAccessException] {
        $backupCleanupFailureSurfaced = $_.Exception.Message -eq 'injected backup cleanup failure'
    }
    if (-not $backupCleanupFailureSurfaced) {
        throw 'A backup cleanup failure after publication must be reported.'
    }
    if ([System.IO.File]::ReadAllText($destination) -ne 'newly-published-report') {
        throw 'A backup cleanup failure must not roll back or corrupt the newly published report.'
    }
    if ([System.IO.File]::Exists($temporary) -or -not [System.IO.File]::Exists($backup)) {
        throw 'The temporary artifact must be removed while the failed backup cleanup remains observable.'
    }
    if ($script:cleanupAttempts.Count -ne 2 -or $script:cleanupAttempts[0] -ne $temporary -or $script:cleanupAttempts[1] -ne $backup) {
        throw 'Both cleanup paths must be attempted in deterministic order.'
    }
    [System.IO.File]::Delete($backup)


    # Independent Patch 052 boundary: both cleanup operations fail after
    # successful publication. Both failures must be attempted; the published
    # report must remain committed and the first cleanup error is surfaced.
    [System.IO.File]::WriteAllText($temporary, 'temporary-for-dual-cleanup-test')
    [System.IO.File]::WriteAllText($backup, 'backup-for-dual-cleanup-test')
    $script:cleanupAttempts = @()
    $deleteBothFailure = {
        param($path)
        $script:cleanupAttempts += $path
        throw [System.UnauthorizedAccessException]::new('injected dual cleanup failure')
    }
    $dualCleanupFailureSurfaced = $false
    try {
        Invoke-AtomicReportPublicationWithCleanup -TemporaryPath $temporary -DestinationPath $destination -BackupPath $backup -Publish {
            param($temporaryPath, $destinationPath, $backupPath)
            [System.IO.File]::WriteAllText($destinationPath, 'committed-despite-dual-cleanup-failure')
        } -DeleteFile $deleteBothFailure
    }
    catch [System.UnauthorizedAccessException] {
        $dualCleanupFailureSurfaced = $_.Exception.Message -eq 'injected dual cleanup failure'
    }
    if (-not $dualCleanupFailureSurfaced) {
        throw 'Dual cleanup failure after publication must be surfaced.'
    }
    if ([System.IO.File]::ReadAllText($destination) -ne 'committed-despite-dual-cleanup-failure') {
        throw 'Dual cleanup failure must not roll back the published destination.'
    }
    if ([System.IO.File]::Exists($temporary) -eq $false -or [System.IO.File]::Exists($backup) -eq $false) {
        throw 'Both injected cleanup failures must leave their respective artifacts observable.'
    }
    if ($script:cleanupAttempts.Count -ne 2 -or $script:cleanupAttempts[0] -ne $temporary -or $script:cleanupAttempts[1] -ne $backup) {
        throw 'Both cleanup failures must be attempted in deterministic order.'
    }
    [System.IO.File]::Delete($temporary)
    [System.IO.File]::Delete($backup)

    Write-Output 'AtomicReportPublisher tests passed.'
}
finally {
    if ([System.IO.Directory]::Exists($tempRoot)) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
