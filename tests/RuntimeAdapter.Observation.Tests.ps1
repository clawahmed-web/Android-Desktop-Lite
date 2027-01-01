$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\src\RuntimeAdapter\RuntimeAdapter.psm1') -Force

$instanceId = [guid]::NewGuid()
$enumerate = { @{ id = 'approved-test-guest'; name = 'Approved test guest'; kind = 'guest' } }
$getCapabilities = { param($candidate) @{ boot = 'unknown'; graphics = 'unknown' } }
$start = { param($candidate, $timeout) @{ success = $true; code = 'OK'; state = 'running'; instanceId = $instanceId } }.GetNewClosure()
$stop = { param($candidate, $timeout) @{ success = $true; code = 'OK'; state = 'stopped'; instanceId = $instanceId } }.GetNewClosure()
$observe = {
    param($candidate, $operation, $observedInstanceId, $remainingMilliseconds)
    $state = if ($operation -eq 'start') { 'ready' } else { 'exited' }
    @{ candidateId = $candidate.id; instanceId = $observedInstanceId; state = $state }
}.GetNewClosure()

$adapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-observation-test' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $observe -StartTimeoutMilliseconds 5000 -StopTimeoutMilliseconds 5000
$started = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'approved-test-guest'
if (-not $started.success -or $started.code -ne 'OK' -or $started.state -ne 'running' -or $started.isSimulation) {
    throw 'Runtime-mode start must require and accept a matching ready observation.'
}
$stopped = Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'approved-test-guest'
if (-not $stopped.success -or $stopped.code -ne 'OK' -or $stopped.state -ne 'stopped' -or $stopped.isSimulation) {
    throw 'Runtime-mode stop must require and accept a matching exited observation.'
}

$wrongInstanceObserve = {
    param($candidate, $operation, $observedInstanceId, $remainingMilliseconds)
    @{ candidateId = $candidate.id; instanceId = [guid]::NewGuid(); state = 'ready' }
}
$wrongInstanceAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-wrong-instance' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $wrongInstanceObserve -StartTimeoutMilliseconds 5000
$wrongInstance = Start-AndroidDesktopLiteRuntime -Adapter $wrongInstanceAdapter -CandidateId 'approved-test-guest'
if ($wrongInstance.success -or $wrongInstance.code -ne 'INVALID_ADAPTER_RESPONSE') {
    throw 'A readiness observation for a different instance must be rejected.'
}

Write-Output 'PASS: runtime-mode start/stop requires matching guest-instance observations.'
