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
    $publish = {
        param($sourcePath, $targetPath, $backupFilePath)
        [System.IO.File]::WriteAllText(
            $sourcePath,
            $json + [Environment]::NewLine,
            [System.Text.UTF8Encoding]::new($false)
        )
        $atomicPublish = {
            param($pendingPath, $destination, $backup)
            if ([System.IO.File]::Exists($destination)) {
                [System.IO.File]::Replace($pendingPath, $destination, $backup)
            }
            else {
                [System.IO.File]::Move($pendingPath, $destination)
            }
        }
        Invoke-AtomicReportPublication -TemporaryPath $sourcePath -DestinationPath $targetPath -BackupPath $backupFilePath -Publish $atomicPublish -MaxAttempts 4 -RetryDelayMilliseconds 15
    }
    Invoke-AtomicReportPublicationWithCleanup -TemporaryPath $temporaryPath -DestinationPath $absoluteOutputPath -BackupPath $backupPath -Publish $publish
    Write-Output "Wrote host capability report to $absoluteOutputPath"
}
