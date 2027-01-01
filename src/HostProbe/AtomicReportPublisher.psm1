function Invoke-AtomicReportPublication {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$TemporaryPath,
        [Parameter(Mandatory)][string]$DestinationPath,
        [Parameter(Mandatory)][string]$BackupPath,
        [Parameter(Mandatory)][scriptblock]$Publish,
        [ValidateRange(1, 10)][int]$MaxAttempts = 4,
        [ValidateRange(0, 1000)][int]$RetryDelayMilliseconds = 15
    )

    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        try {
            & $Publish $TemporaryPath $DestinationPath $BackupPath
            return
        }
        catch [System.IO.IOException] {
            if ($attempt -ge $MaxAttempts) {
                throw
            }
            if ($RetryDelayMilliseconds -gt 0) {
                Start-Sleep -Milliseconds $RetryDelayMilliseconds
            }
        }
    }
    throw 'Could not atomically publish the host capability report.'
}

function Invoke-AtomicReportPublicationWithCleanup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$TemporaryPath,
        [Parameter(Mandatory)][string]$DestinationPath,
        [Parameter(Mandatory)][string]$BackupPath,
        [Parameter(Mandatory)][scriptblock]$Publish,
        [scriptblock]$DeleteFile,
        [ValidateRange(1, 10)][int]$MaxAttempts = 4,
        [ValidateRange(0, 1000)][int]$RetryDelayMilliseconds = 15
    )

    if ($null -eq $DeleteFile) {
        $DeleteFile = { param($Path) [System.IO.File]::Delete($Path) }
    }

    $publicationError = $null
    try {
        & $Publish $TemporaryPath $DestinationPath $BackupPath
    }
    catch {
        $publicationError = $_.Exception
    }

    $cleanupErrors = [System.Collections.Generic.List[System.Exception]]::new()
    foreach ($path in @($TemporaryPath, $BackupPath)) {
        if ([System.IO.File]::Exists($path)) {
            try {
                & $DeleteFile $path
            }
            catch {
                $cleanupErrors.Add($_.Exception)
            }
        }
    }

    if ($null -ne $publicationError) {
        throw $publicationError
    }
    if ($cleanupErrors.Count -gt 0) {
        throw $cleanupErrors[0]
    }
}

Export-ModuleMember -Function Invoke-AtomicReportPublication, Invoke-AtomicReportPublicationWithCleanup
