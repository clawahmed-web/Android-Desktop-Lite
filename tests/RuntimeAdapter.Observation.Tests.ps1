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
if (-not $started.success -or $started.code -ne 'OK' -or $started.state -ne 'running' -or $started.isSimulation) { throw 'Runtime-mode start must require and accept a matching ready observation.' }
$stopped = Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'approved-test-guest'
if (-not $stopped.success -or $stopped.code -ne 'OK' -or $stopped.state -ne 'stopped' -or $stopped.isSimulation) { throw 'Runtime-mode stop must require and accept a matching exited observation.' }

$wrongInstanceObserve = { param($candidate, $operation, $observedInstanceId, $remainingMilliseconds) @{ candidateId = $candidate.id; instanceId = [guid]::NewGuid(); state = 'ready' } }
$wrongInstanceAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-wrong-instance' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $wrongInstanceObserve -StartTimeoutMilliseconds 5000
$wrongInstance = Start-AndroidDesktopLiteRuntime -Adapter $wrongInstanceAdapter -CandidateId 'approved-test-guest'
if ($wrongInstance.success -or $wrongInstance.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A readiness observation for a different instance must be rejected.' }

$wrongCandidateObserve = { param($candidate, $operation, $observedInstanceId, $remainingMilliseconds) @{ candidateId = 'different-guest'; instanceId = $observedInstanceId; state = 'ready' } }
$wrongCandidateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-wrong-candidate' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $wrongCandidateObserve -StartTimeoutMilliseconds 5000
$wrongCandidate = Start-AndroidDesktopLiteRuntime -Adapter $wrongCandidateAdapter -CandidateId 'approved-test-guest'
if ($wrongCandidate.success -or $wrongCandidate.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A readiness observation for a different candidate must be rejected.' }

$invalidStateObserve = { param($candidate, $operation, $observedInstanceId, $remainingMilliseconds) @{ candidateId = $candidate.id; instanceId = $observedInstanceId; state = 'running' } }
$invalidStateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-invalid-state' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $invalidStateObserve -StartTimeoutMilliseconds 5000
$invalidState = Start-AndroidDesktopLiteRuntime -Adapter $invalidStateAdapter -CandidateId 'approved-test-guest'
if ($invalidState.success -or $invalidState.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A transition result must not substitute for the required guest observation state.' }

$wrongCandidateStopObserve = { param($candidate, $operation, $observedInstanceId, $remainingMilliseconds) $candidateId = if ($operation -eq 'start') { $candidate.id } else { 'different-guest' }; $state = if ($operation -eq 'start') { 'ready' } else { 'exited' }; @{ candidateId = $candidateId; instanceId = $observedInstanceId; state = $state } }.GetNewClosure()
$wrongCandidateStopAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-wrong-stop-candidate' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $wrongCandidateStopObserve -StartTimeoutMilliseconds 5000 -StopTimeoutMilliseconds 5000
$wrongCandidateStopStart = Start-AndroidDesktopLiteRuntime -Adapter $wrongCandidateStopAdapter -CandidateId 'approved-test-guest'
if (-not $wrongCandidateStopStart.success) { throw 'The stop identity regression requires a successful matching start.' }
$wrongCandidateStop = Stop-AndroidDesktopLiteRuntime -Adapter $wrongCandidateStopAdapter -CandidateId 'approved-test-guest'
if ($wrongCandidateStop.success -or $wrongCandidateStop.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A stop observation for a different candidate must be rejected.' }

$wrongInstanceStopObserve = {
    param($candidate, $operation, $observedInstanceId, $remainingMilliseconds)
    $instance = if ($operation -eq 'start') { $observedInstanceId } else { [guid]::NewGuid() }
    $state = if ($operation -eq 'start') { 'ready' } else { 'exited' }
    @{ candidateId = $candidate.id; instanceId = $instance; state = $state }
}.GetNewClosure()
$wrongInstanceStopAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-wrong-stop-instance' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $wrongInstanceStopObserve -StartTimeoutMilliseconds 5000 -StopTimeoutMilliseconds 5000
$wrongInstanceStopStart = Start-AndroidDesktopLiteRuntime -Adapter $wrongInstanceStopAdapter -CandidateId 'approved-test-guest'
if (-not $wrongInstanceStopStart.success) { throw 'The stop instance regression requires a successful matching start.' }
$wrongInstanceStop = Stop-AndroidDesktopLiteRuntime -Adapter $wrongInstanceStopAdapter -CandidateId 'approved-test-guest'
if ($wrongInstanceStop.success -or $wrongInstanceStop.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A stop observation for a different guest instance must be rejected.' }


$malformedCandidateObserve = { param($candidate, $operation, $observedInstanceId, $remainingMilliseconds) @{ candidateId = @($candidate.id); instanceId = $observedInstanceId; state = 'ready' } }
$malformedCandidateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-malformed-observation-candidate' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $malformedCandidateObserve -StartTimeoutMilliseconds 5000
$malformedCandidate = Start-AndroidDesktopLiteRuntime -Adapter $malformedCandidateAdapter -CandidateId 'approved-test-guest'
if ($malformedCandidate.success -or $malformedCandidate.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'An observation with a non-scalar candidate identity must be rejected.' }

$emptyInstanceObserve = { param($candidate, $operation, $observedInstanceId, $remainingMilliseconds) @{ candidateId = $candidate.id; instanceId = [guid]::Empty; state = 'ready' } }
$emptyInstanceAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-empty-observation-instance' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $emptyInstanceObserve -StartTimeoutMilliseconds 5000
$emptyInstance = Start-AndroidDesktopLiteRuntime -Adapter $emptyInstanceAdapter -CandidateId 'approved-test-guest'
if ($emptyInstance.success -or $emptyInstance.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'An empty guest instance identity must be rejected.' }

Write-Output 'PASS: runtime-mode start/stop requires matching candidate and guest-instance observations.'

# Patch 038: reject collection-valued state observations even when they contain "ready".
$malformedStateObserve = {
    param($candidate, $operation, $observedInstanceId, $remainingMilliseconds)
    @{ candidateId = $candidate.id; instanceId = $observedInstanceId; state = @('ready') }
}
$malformedStateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-malformed-observation-state' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop -ObserveGuestState $malformedStateObserve -StartTimeoutMilliseconds 5000
$malformedState = Start-AndroidDesktopLiteRuntime -Adapter $malformedStateAdapter -CandidateId 'approved-test-guest'
if ($malformedState.success -or $malformedState.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A collection-valued observation state must be rejected even when it contains a valid state token.' }


$collectionCodeStart = { param($candidate, $timeout) @{ success = $true; code = @('OK'); state = 'running'; instanceId = $instanceId } }.GetNewClosure()
$collectionCodeAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-collection-code' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $collectionCodeStart -Stop $stop -ObserveGuestState $observe -StartTimeoutMilliseconds 5000
$collectionCode = Start-AndroidDesktopLiteRuntime -Adapter $collectionCodeAdapter -CandidateId 'approved-test-guest'
if ($collectionCode.success -or $collectionCode.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A collection-valued transition code must be rejected before guest observation.' }

$collectionStateStart = { param($candidate, $timeout) @{ success = $true; code = 'OK'; state = @('running'); instanceId = $instanceId } }.GetNewClosure()
$collectionStateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'runtime-collection-transition-state' -Mode Runtime -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $collectionStateStart -Stop $stop -ObserveGuestState $observe -StartTimeoutMilliseconds 5000
$collectionState = Start-AndroidDesktopLiteRuntime -Adapter $collectionStateAdapter -CandidateId 'approved-test-guest'
if ($collectionState.success -or $collectionState.code -ne 'INVALID_ADAPTER_RESPONSE') { throw 'A collection-valued transition state must be rejected before guest observation.' }
