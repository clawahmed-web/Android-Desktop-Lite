$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeLifecycle\RuntimeLifecycle.psm1'
$contractPath = Join-Path $PSScriptRoot '..\docs\decisions\runtime-lifecycle.md'
$moduleText = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($modulePath))
$contract = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($contractPath))
foreach ($requiredText in @('simulationOnly', 'start', 'running', 'stop-requested', 'stopped', 'failed', 'INVALID_TRANSITION', 'No process')) {
    if (-not $contract.Contains($requiredText)) { throw "Runtime lifecycle contract is missing: $requiredText" }
}
if ($moduleText -match '(?i)Start-Process|ProcessStartInfo|System\.Diagnostics\.Process|Invoke-WebRequest|Invoke-RestMethod|HttpClient|WebClient') {
    throw 'Patch 015 must remain in-memory and must not launch a process or use network APIs.'
}

Import-Module $modulePath -Force
$model = New-AndroidDesktopLiteRuntimeLifecycleModel
$first = New-AndroidDesktopLiteRuntimeLifecycleInstance -Model $model -InstanceId 'guest-one'
$second = New-AndroidDesktopLiteRuntimeLifecycleInstance -Model $model -InstanceId 'guest-two'
if (-not $first.success -or $first.state -ne 'stopped' -or -not $first.simulationOnly -or $first.processStarted -or $first.processStopped) {
    throw 'New lifecycle instances must start stopped and explicitly simulation-only.'
}
if (-not $second.success -or $second.state -ne 'stopped') { throw 'Second in-memory instance was not created stopped.' }
if ((New-AndroidDesktopLiteRuntimeLifecycleInstance -Model $model -InstanceId 'guest-one').code -ne 'INSTANCE_EXISTS') {
    throw 'Duplicate instance IDs must be rejected.'
}
if ((New-AndroidDesktopLiteRuntimeLifecycleInstance -Model $model -InstanceId '').code -ne 'INVALID_INPUT') {
    throw 'Empty instance IDs must be rejected.'
}
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $model -InstanceId 'missing').code -ne 'UNKNOWN_INSTANCE') {
    throw 'Unknown instance queries must be rejected.'
}

$started = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'start'
if (-not $started.success -or $started.state -ne 'start' -or -not $started.simulationOnly -or $started.processStarted) {
    throw 'Start request did not enter the simulation-only start state.'
}
$repeatedStart = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'start'
if ($repeatedStart.success -or $repeatedStart.code -ne 'INVALID_TRANSITION' -or $repeatedStart.state -ne 'start') {
    throw 'Repeated start must fail without changing state.'
}
if ((Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'complete-start').code -ne 'INVALID_OUTCOME') {
    throw 'Start completion must require an explicit simulated outcome.'
}
$running = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'complete-start' -Outcome 'success'
if (-not $running.success -or $running.state -ne 'running') { throw 'Successful simulated start did not enter running.' }
$stopRequested = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'request-stop'
if (-not $stopRequested.success -or $stopRequested.state -ne 'stop-requested' -or $stopRequested.processStopped) {
    throw 'Stop request did not enter stop-requested without stopping a process.'
}
$repeatedStop = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'request-stop'
if ($repeatedStop.success -or $repeatedStop.code -ne 'INVALID_TRANSITION' -or $repeatedStop.state -ne 'stop-requested') {
    throw 'Repeated stop request must fail without changing state.'
}
$stopped = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'complete-stop' -Outcome 'success'
if (-not $stopped.success -or $stopped.state -ne 'stopped') { throw 'Successful simulated stop did not enter stopped.' }
$completeAgain = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'complete-stop' -Outcome 'success'
if ($completeAgain.success -or $completeAgain.code -ne 'INVALID_TRANSITION' -or $completeAgain.state -ne 'stopped') {
    throw 'Repeated stop completion must fail without changing state.'
}

$failedStart = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'start'
$failedStartResult = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'complete-start' -Outcome 'failure'
if (-not $failedStart.success -or $failedStartResult.success -or $failedStartResult.code -ne 'SIMULATED_START_FAILURE' -or $failedStartResult.state -ne 'failed' -or $failedStartResult.simulatedOutcome -ne 'failure') {
    throw 'A simulated start failure must transition to failed.'
}
$reset = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'reset'
if (-not $reset.success -or $reset.state -ne 'stopped') { throw 'Explicit reset must recover failed state to stopped.' }
$retryStart = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'start'
$retryRunning = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'complete-start' -Outcome 'success'
$retryStop = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'request-stop'
$failedStop = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'complete-stop' -Outcome 'failure'
if (-not $retryStart.success -or -not $retryRunning.success -or -not $retryStop.success -or $failedStop.success -or $failedStop.code -ne 'SIMULATED_STOP_FAILURE' -or $failedStop.state -ne 'failed' -or $failedStop.simulatedOutcome -ne 'failure') {
    throw 'A simulated stop failure did not transition to failed after a retry.'
}
$recoveredStop = Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'reset'
if (-not $recoveredStop.success -or $recoveredStop.state -ne 'stopped') { throw 'Failed stop recovery did not return to stopped.' }
if ((Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-two' -Operation 'reset').code -ne 'INVALID_TRANSITION') {
    throw 'Reset must be accepted only from failed.'
}
if ((Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'launch').code -ne 'INVALID_OPERATION') {
    throw 'Unknown lifecycle operations must return a stable result code.'
}
if ((Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'guest-one' -Operation 'request-stop' -Outcome 'success').code -ne 'INVALID_OUTCOME') {
    throw 'Outcomes must be rejected for operations that do not accept one.'
}
if ((Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $model -InstanceId 'missing' -Operation 'start').code -ne 'UNKNOWN_INSTANCE') {
    throw 'Transitions for unknown instances must be rejected.'
}
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $model -InstanceId 'guest-one').state -ne 'stopped') {
    throw 'Transitions for guest-two altered guest-one state.'
}
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $model -InstanceId 'guest-two').state -ne 'stopped') {
    throw 'Recovered guest-two did not remain stopped.'
}

$corruptStateModel = New-AndroidDesktopLiteRuntimeLifecycleModel
$corruptStateModel.instances.Add('guest-corrupt', 'booting')
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $corruptStateModel -InstanceId 'guest-corrupt').code -ne 'INVALID_MODEL') {
    throw 'Lifecycle models with an unknown internal state must be rejected.'
}
$corruptIdModel = New-AndroidDesktopLiteRuntimeLifecycleModel
$corruptIdModel.instances.Add('Invalid_ID', 'stopped')
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $corruptIdModel -InstanceId 'guest-one').code -ne 'INVALID_MODEL') {
    throw 'Lifecycle models with an invalid stored instance ID must be rejected.'
}

Write-Output 'PASS: simulated lifecycle transitions, failure/recovery, repeated/invalid requests, unknown instances, isolation, and no process/network APIs.'


# Patch 054: identifiers and lifecycle tokens are case-sensitive.
$upperInput = New-AndroidDesktopLiteRuntimeLifecycleInstance -Model (New-AndroidDesktopLiteRuntimeLifecycleModel) -InstanceId 'Guest-One'
if ($upperInput.code -ne 'INVALID_INPUT') {
    throw 'Uppercase instance IDs must be rejected rather than normalized implicitly.'
}
$upperKeyModel = New-AndroidDesktopLiteRuntimeLifecycleModel
$upperKeyModel.instances.Add('Guest-One', 'stopped')
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $upperKeyModel -InstanceId 'guest-one').code -ne 'INVALID_MODEL') {
    throw 'Lifecycle models with uppercase stored IDs must be rejected.'
}
$upperStateModel = New-AndroidDesktopLiteRuntimeLifecycleModel
$upperStateModel.instances.Add('guest-upper-state', 'RUNNING')
if ((Get-AndroidDesktopLiteRuntimeLifecycleState -Model $upperStateModel -InstanceId 'guest-upper-state').code -ne 'INVALID_MODEL') {
    throw 'Lifecycle models with uppercase state tokens must be rejected.'
}
$upperOperationModel = New-AndroidDesktopLiteRuntimeLifecycleModel
[void](New-AndroidDesktopLiteRuntimeLifecycleInstance -Model $upperOperationModel -InstanceId 'guest-operation')
if ((Invoke-AndroidDesktopLiteRuntimeLifecycleTransition -Model $upperOperationModel -InstanceId 'guest-operation' -Operation 'START').code -ne 'INVALID_OPERATION') {
    throw 'Uppercase lifecycle operation tokens must be rejected.'
}
