$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../src/RuntimeAdapter/RuntimeAdapter.psm1') -Force

function Assert-Transition {
    param($Result, [bool]$Success, [string]$Code, [string]$State)
    if ($Result.success -ne $Success -or $Result.code -ne $Code -or $Result.state -ne $State -or $Result.isSimulation) {
        throw "Unexpected runtime result. Expected success=$Success, code=$Code, state=$State. Got success=$($Result.success), code=$($Result.code), state=$($Result.state)."
    }
}

$fixture = @{
    instanceId = [guid]::NewGuid()
    staleInstanceId = [guid]::NewGuid()
    requestedInstanceId = $null
    enumerations = 0
    requests = 0
    observations = 0
    action = 'success'
    observation = 'matching'
}
$enumerate = {
    $fixture.enumerations++
    @{ id = 'test-guest'; name = 'Test guest'; kind = 'guest' }
    @{ id = 'test-backend'; name = 'Test backend'; kind = 'backend' }
}.GetNewClosure()
$getCapabilities = { param($candidate) @{ guestBoot = 'unknown' } }
$start = {
    param($candidate)
    $fixture.requests++
    if ($fixture.action -eq 'reject') { return @{ success = $false; code = 'INVALID_TRANSITION'; state = 'stopped' } }
    $transition = @{ success = $true; code = 'OK'; state = 'running' }
    if ($fixture.action -eq 'success') { $transition.instanceId = $fixture.instanceId }
    if ($fixture.action -eq 'empty-id') { $transition.instanceId = [guid]::Empty }
    if ($fixture.action -eq 'text-id') { $transition.instanceId = [string]$fixture.instanceId }
    if ($fixture.action -eq 'array-id') { $transition.instanceId = @($fixture.instanceId) }
    return $transition
}.GetNewClosure()
$stop = {
    param($candidate)
    $fixture.requests++
    @{ success = $true; code = 'OK'; state = 'stopped'; instanceId = $fixture.instanceId }
}.GetNewClosure()
$observe = {
    param($candidate, $operation, $instanceId)
    $fixture.observations++
    $fixture.requestedInstanceId = $instanceId
    if ($fixture.observation -eq 'throws') { throw 'synthetic private source text' }
    if ($fixture.observation -eq 'nonterminating-error') { Write-Error 'synthetic private source text' -ErrorAction Continue }
    if ($fixture.observation -eq 'null') { return $null }
    $state = if ($operation -eq 'start') { 'ready' } else { 'exited' }
    $report = @{ candidateId = $candidate.id; instanceId = $instanceId; state = $state }
    switch ($fixture.observation) {
        'unknown' { $report.state = 'unknown' }
        'wrong-state' { $report.state = if ($operation -eq 'start') { 'exited' } else { 'ready' } }
        'bad-state' { $report.state = @('ready') }
        'wrong-candidate' { $report.candidateId = 'other-guest' }
        'stale-instance' { $report.instanceId = $fixture.staleInstanceId }
        'text-id' { $report.instanceId = [string]$instanceId }
        'extra-record' { $report }
    }
    $report
}.GetNewClosure()
$parameters = @{
    AdapterId = 'observation-test'
    Mode = 'Runtime'
    Enumerate = $enumerate
    GetCapabilities = $getCapabilities
    Start = $start
    Stop = $stop
}
$withoutObserver = New-AndroidDesktopLiteRuntimeAdapter @parameters
Assert-Transition (Start-AndroidDesktopLiteRuntime -Adapter $withoutObserver -CandidateId 'test-guest') $false 'INVALID_ADAPTER' 'failed'
Assert-Transition (Stop-AndroidDesktopLiteRuntime -Adapter $withoutObserver -CandidateId 'test-guest') $false 'INVALID_ADAPTER' 'failed'
if ($fixture.requests -ne 0 -or $fixture.enumerations -ne 0) { throw 'Missing observer must block all transition callbacks.' }

$list = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $withoutObserver
$capabilities = Get-AndroidDesktopLiteRuntimeCapabilities -Adapter $withoutObserver -CandidateId 'test-guest'
if (-not $list.success -or $list.candidates.Count -ne 2 -or -not $capabilities.success -or
    $capabilities.capabilities.guestBoot -ne 'unknown') {
    throw 'The start/stop observation gate must preserve read-only calls and unknown capabilities.'
}

$adapter = New-AndroidDesktopLiteRuntimeAdapter @parameters -ObserveGuestState $observe
$started = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest'
Assert-Transition $started $true 'OK' 'running'
if ($fixture.observations -ne 1 -or $fixture.requestedInstanceId -ne $fixture.instanceId) {
    throw 'Start must request the observation for the action instance.'
}
Assert-Transition (Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest') $true 'OK' 'stopped'
if ($fixture.observations -ne 2 -or $fixture.requestedInstanceId -ne $fixture.instanceId) {
    throw 'Stop must request the observation for the action instance.'
}
if ($started.PSObject.Properties.Name -contains 'instanceId') { throw 'Instance ID must stay private to the provider.' }

Assert-Transition (Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-backend') $false 'UNSUPPORTED_TARGET_KIND' 'failed'
Assert-Transition (Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'other-guest') $false 'UNKNOWN_CANDIDATE' 'unknown'
if ($fixture.requests -ne 2 -or $fixture.observations -ne 2) { throw 'Unselected or backend candidates must not reach callbacks.' }

foreach ($action in @('missing-id', 'empty-id', 'text-id', 'array-id')) {
    $fixture.action = $action
    Assert-Transition (Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest') $false 'INVALID_ADAPTER_RESPONSE' 'unknown'
}
$fixture.action = 'reject'
Assert-Transition (Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest') $false 'INVALID_TRANSITION' 'stopped'
if ($fixture.observations -ne 2) { throw 'A failed or invalid action must not trigger a confirmation call.' }
$fixture.action = 'success'

foreach ($badReport in @('wrong-candidate', 'stale-instance', 'text-id', 'bad-state', 'null', 'extra-record')) {
    $fixture.observation = $badReport
    Assert-Transition (Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest') $false 'INVALID_ADAPTER_RESPONSE' 'unknown'
    Assert-Transition (Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest') $false 'INVALID_ADAPTER_RESPONSE' 'unknown'
}
foreach ($inconclusive in @('unknown', 'wrong-state', 'throws', 'nonterminating-error')) {
    $fixture.observation = $inconclusive
    $result = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest'
    Assert-Transition $result $false 'ADAPTER_FAILURE' 'unknown'
    Assert-Transition (Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'test-guest') $false 'ADAPTER_FAILURE' 'unknown'
    if (($result | ConvertTo-Json -Compress) -match 'synthetic private source text') {
        throw 'Observer exception details must remain private.'
    }
}

Write-Output 'PASS: runtime start and stop require matching observations for the exact guest and launch instance.'
