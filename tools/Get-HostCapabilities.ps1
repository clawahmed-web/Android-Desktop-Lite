[CmdletBinding()]
param(
    [string]$OutputPath
)

$modulePath = Join-Path $PSScriptRoot '..\src\HostProbe\HostProbe.psm1'
Import-Module $modulePath -Force

$capabilities = Get-AndroidDesktopLiteHostCapabilities
$json = $capabilities | ConvertTo-Json -Depth 8

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $json
}
else {
    $absoluteOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
    $parentDirectory = [System.IO.Path]::GetDirectoryName($absoluteOutputPath)
    if (-not [System.IO.Directory]::Exists($parentDirectory)) {
        [System.IO.Directory]::CreateDirectory($parentDirectory) | Out-Null
    }
    $temporaryPath = Join-Path $parentDirectory ('.' + [System.IO.Path]::GetFileName($absoluteOutputPath) + '.' + [guid]::NewGuid().ToString('N') + '.tmp')
    $backupPath = $temporaryPath + '.bak'
    $publisherModule = Join-Path $PSScriptRoot '..\src\HostProbe\AtomicReportPublisher.psm1'
    Import-Module $publisherModule -Force
    try {
        [System.IO.File]::WriteAllText(
            $temporaryPath,
            $json + [Environment]::NewLine,
            [System.Text.UTF8Encoding]::new($false)
        )
        $publish = {
            param($sourcePath, $targetPath, $backupFilePath)
            if ([System.IO.File]::Exists($targetPath)) {
                [System.IO.File]::Replace($sourcePath, $targetPath, $backupFilePath)
            }
            else {
                [System.IO.File]::Move($sourcePath, $targetPath)
            }
        }
        Invoke-AtomicReportPublication -TemporaryPath $temporaryPath -DestinationPath $absoluteOutputPath -BackupPath $backupPath -Publish $publish -MaxAttempts 4 -RetryDelayMilliseconds 15
    }
    finally {
        if ([System.IO.File]::Exists($temporaryPath)) {
            [System.IO.File]::Delete($temporaryPath)
        }
        if ([System.IO.File]::Exists($backupPath)) {
            [System.IO.File]::Delete($backupPath)
        }
    }
    Write-Output "Wrote host capability report to $absoluteOutputPath"
}
