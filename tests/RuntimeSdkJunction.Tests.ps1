$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot '..\src\RuntimeDiscovery\RuntimeDiscovery.psm1') -Force

$root = Join-Path ([System.IO.Path]::GetTempPath()) ('adl-sdk-junction-' + [guid]::NewGuid().ToString('N'))
$outside = Join-Path ([System.IO.Path]::GetTempPath()) ('adl-sdk-target-' + [guid]::NewGuid().ToString('N'))
$j = Join-Path $root 'platform-tools'
try {
    $null = New-Item -ItemType Directory -Path $root -Force
    $null = New-Item -ItemType Directory -Path $outside -Force
    $null = New-Item -ItemType Junction -Path $j -Target $outside -ErrorAction Stop
    $result = Get-AndroidDesktopLiteSdkInventory -SdkRoot $root
    if (-not $result.success) { throw 'A safe SDK root was unexpectedly rejected.' }
    if ($result.components['platform-tools']) {
        throw 'A junction-backed SDK component must not be reported as present.'
    }
    Write-Output 'PASS: junction-backed component rejected'
}
finally {
    if (Test-Path -LiteralPath $j) { Remove-Item -LiteralPath $j -Force }
    if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force }
    if (Test-Path -LiteralPath $outside) { Remove-Item -LiteralPath $outside -Recurse -Force }
}
