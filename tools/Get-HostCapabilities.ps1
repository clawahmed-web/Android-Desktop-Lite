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
    [System.IO.File]::WriteAllText(
        $absoluteOutputPath,
        $json + [Environment]::NewLine,
        [System.Text.UTF8Encoding]::new($false)
    )
    Write-Output "Wrote host capability report to $absoluteOutputPath"
}
