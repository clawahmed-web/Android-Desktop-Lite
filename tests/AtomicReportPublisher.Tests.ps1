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

    Write-Output 'AtomicReportPublisher tests passed.'
}
finally {
    if ([System.IO.Directory]::Exists($tempRoot)) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
