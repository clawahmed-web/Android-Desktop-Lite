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

Export-ModuleMember -Function Invoke-AtomicReportPublication
