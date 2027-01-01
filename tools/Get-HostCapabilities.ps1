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
    try {
        [System.IO.File]::WriteAllText(
            $temporaryPath,
            $json + [Environment]::NewLine,
            [System.Text.UTF8Encoding]::new($false)
        )
        $writeCompleted = $false
        for ($attempt = 0; $attempt -lt 4; $attempt++) {
            try {
                if ([System.IO.File]::Exists($absoluteOutputPath)) {
                    [System.IO.File]::Replace($temporaryPath, $absoluteOutputPath, $backupPath)
                }
                else {
                    [System.IO.File]::Move($temporaryPath, $absoluteOutputPath)
                }
                $writeCompleted = $true
                break
            }
            catch [System.IO.IOException] {
                if ($attempt -ge 3) {
                    throw
                }
                Start-Sleep -Milliseconds 15
            }
        }
        if (-not $writeCompleted) {
            throw 'Could not atomically publish the host capability report.'
        }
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
