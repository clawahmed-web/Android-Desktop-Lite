$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot '..\src\RuntimeDiscovery\RuntimeDiscovery.psm1') -Force
$temp = Join-Path ([System.IO.Path]::GetTempPath()) ('adl-sdk-inventory-' + [guid]::NewGuid().ToString('N'))
try {
    $null = New-Item -ItemType Directory -Path $temp -Force
    $null = New-Item -ItemType Directory -Path (Join-Path $temp 'platform-tools') -Force
    $null = New-Item -ItemType Directory -Path (Join-Path $temp 'platforms') -Force
    $result = Get-AndroidDesktopLiteSdkInventory -SdkRoot $temp
    if (-not $result.success -or -not $result.components['platform-tools'] -or
        -not $result.components['platforms'] -or $result.components['emulator']) {
        throw 'Presence-only SDK inventory returned unexpected component states.'
    }
    if ($result.componentStates['platform-tools'] -ne 'Present' -or
        $result.componentStates['platforms'] -ne 'Present' -or
        $result.componentStates['emulator'] -ne 'Missing') {
        throw 'SDK inventory diagnostic states are incorrect.'
    }
    if ($result.note -notmatch 'does not execute') { throw 'Inventory safety boundary is missing.' }
}
finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
