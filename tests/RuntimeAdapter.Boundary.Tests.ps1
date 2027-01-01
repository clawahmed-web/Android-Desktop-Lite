$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\src\RuntimeAdapter\RuntimeAdapter.psm1') -Force

$makeCandidates = {
    param([int]$Count)
    1..$Count | ForEach-Object {
        @{ id = ('guest-' + $_); name = ('Guest ' + $_); kind = 'guest' }
    }
}.GetNewClosure()
$getCapabilities = { param($candidate) return @{ boot = 'unknown' } }
$start = { param($candidate) return @{ success = $true; code = 'OK'; state = 'running' } }
$stop = { param($candidate) return @{ success = $true; code = 'OK'; state = 'stopped' } }

$atLimit = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'boundary-test' -Mode Simulation -Enumerate { & $makeCandidates 256 } -GetCapabilities $getCapabilities -Start $start -Stop $stop
$accepted = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $atLimit
if (-not $accepted.success -or $accepted.candidates.Count -ne 256) {
    throw 'Exactly 256 runtime candidates must be accepted.'
}

$overLimit = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'boundary-test' -Mode Simulation -Enumerate { & $makeCandidates 257 } -GetCapabilities $getCapabilities -Start $start -Stop $stop
$rejected = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $overLimit
if ($rejected.success -or $rejected.code -ne 'INVALID_ADAPTER_RESPONSE') {
    throw '257 runtime candidates must be rejected.'
}

Write-Output 'PASS: candidate enumeration accepts the 256-item limit and rejects 257.'
