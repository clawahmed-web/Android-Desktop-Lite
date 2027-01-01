$contractPath = Join-Path $PSScriptRoot '..\docs\decisions\runtime-adapter-contract.md'
$contract = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($contractPath))
foreach ($requiredText in @('schemaVersion', 'isSimulation', 'guest or backend', 'supported, unsupported, or unknown', 'INVALID_TRANSITION', 'No process')) {
    if (-not $contract.Contains($requiredText)) {
        throw "Runtime adapter contract documentation is missing: $requiredText"
    }
}

$ErrorActionPreference = 'Stop'
$moduleSource = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\src\RuntimeAdapter\RuntimeAdapter.psm1')))
if (-not $moduleSource.TrimEnd().EndsWith(')')) {
    throw 'Runtime adapter module must end at its Export-ModuleMember declaration.'
}

$matrixPath = Join-Path $PSScriptRoot 'Invoke-RuntimeAdapterMatrix.ps1'
$matrixSource = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($matrixPath))
foreach ($requiredMatrixText in @('exactly two distinct', '$Executables.Count -ne 2', 'IsNullOrWhiteSpace', 'Select-Object -Unique', 'Start-Process', 'ArgumentList', '-Wait', '-PassThru', '-NoNewWindow', '.ExitCode')) {
    if (-not $matrixSource.Contains($requiredMatrixText)) {
        throw "Runtime adapter matrix guard is missing: $requiredMatrixText"
    }
}
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeAdapter\RuntimeAdapter.psm1'
Import-Module $modulePath -Force

$state = @{ guest = 'stopped'; starts = 0; stops = 0 }
$enumerate = {
    @(
        @{ id = 'fake-android-guest'; name = 'Fake Android guest'; kind = 'guest' }
        @{ id = 'fake-qemu-backend'; name = 'Fake QEMU backend'; kind = 'backend' }
    )
}.GetNewClosure()
$getCapabilities = {
    param($candidate)
    if ($candidate.id -eq 'fake-android-guest') {
        return [ordered]@{ guestBoot = 'unknown'; hardwareAcceleration = 'unknown'; graphics = 'unknown' }
    }
    return [ordered]@{ hardwareAcceleration = 'supported'; androidGuest = 'unsupported' }
}.GetNewClosure()
$start = {
    param($candidate)
    if ($state.guest -eq 'running') {
        return @{ success = $false; code = 'INVALID_TRANSITION'; state = 'running' }
    }
    $state.guest = 'running'
    $state.starts++
    return @{ success = $true; code = 'OK'; state = 'running' }
}.GetNewClosure()
$stop = {
    param($candidate)
    if ($state.guest -ne 'running') {
        return @{ success = $false; code = 'INVALID_TRANSITION'; state = 'stopped' }
    }
    $state.guest = 'stopped'
    $state.stops++
    return @{ success = $true; code = 'OK'; state = 'stopped' }
}.GetNewClosure()

$adapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-test-adapter' -Mode Simulation -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $start -Stop $stop

$listed = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $adapter
if (-not $listed.success -or $listed.code -ne 'OK' -or $listed.candidates.Count -ne 2 -or -not $listed.isSimulation) {
    throw 'Enumeration did not return both explicitly simulated candidates.'
}
if ($listed.candidates[1].kind -ne 'backend') {
    throw 'Backend candidates must remain distinct from Android guests.'
}

$badEnumeration = { @{ id = 'bad-guest'; name = 'Bad candidate'; kind = 'unknown-kind' } }.GetNewClosure()
$badCandidateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-bad-candidate' -Mode Simulation -Enumerate $badEnumeration -GetCapabilities $getCapabilities -Start $start -Stop $stop
$badCandidates = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $badCandidateAdapter
if ($badCandidates.success -or $badCandidates.code -ne 'INVALID_ADAPTER_RESPONSE') {
    throw 'Malformed candidate records must be rejected.'
}

$nonScalarEnumerations = @(
    { @{ id = @('array-id'); name = 'Array ID'; kind = 'guest' } },
    { @{ id = 'object-name'; name = @{ label = 'Object name' }; kind = 'guest' } },
    { @{ id = 'array-kind'; name = 'Array kind'; kind = @('guest') } },
    { @{ id = 17; name = 'Numeric ID'; kind = 'guest' } },
    { @{ id = 'boolean-name'; name = $true; kind = 'guest' } },
    { @{ id = 'null-kind'; name = 'Null kind'; kind = $null } }
)
foreach ($nonScalarEnumeration in $nonScalarEnumerations) {
    $nonScalarAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-non-scalar' -Mode Simulation -Enumerate $nonScalarEnumeration -GetCapabilities $getCapabilities -Start $start -Stop $stop
    $nonScalarCandidates = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $nonScalarAdapter
    if ($nonScalarCandidates.success -or $nonScalarCandidates.code -ne 'INVALID_ADAPTER_RESPONSE') {
        throw 'Non-string candidate id, name, and kind values must be rejected before coercion.'
    }
}
$invalidCandidateEnumerations = @(
    { @{ id = ''; name = 'Empty ID'; kind = 'guest' } },
    { @{ id = 'blank-name'; name = ' '; kind = 'guest' } },
    { @{ id = 'unsupported-kind'; name = 'Unsupported'; kind = 'unknown' } },
    { @{ id = ('a' * 81); name = 'Long ID'; kind = 'guest' } }
)
foreach ($invalidCandidateEnumeration in $invalidCandidateEnumerations) {
    $invalidCandidateAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-invalid-candidate' -Mode Simulation -Enumerate $invalidCandidateEnumeration -GetCapabilities $getCapabilities -Start $start -Stop $stop
    $invalidCandidates = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $invalidCandidateAdapter
    if ($invalidCandidates.success -or $invalidCandidates.code -ne 'INVALID_ADAPTER_RESPONSE') {
        throw 'Invalid candidate identifiers, names, or kinds must be rejected.'
    }
}
$oversizedEnumeration = {
    1..257 | ForEach-Object {
        @{ id = ('guest-' + $_); name = ('Guest ' + $_); kind = 'guest' }
    }
}.GetNewClosure()
$oversizedAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-oversized' -Mode Simulation -Enumerate $oversizedEnumeration -GetCapabilities $getCapabilities -Start $start -Stop $stop
$oversizedCandidates = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $oversizedAdapter
if ($oversizedCandidates.success -or $oversizedCandidates.code -ne 'INVALID_ADAPTER_RESPONSE') {
    throw 'Candidate enumeration above the 256-item resource limit must be rejected.'
}

$capabilities = Get-AndroidDesktopLiteRuntimeCapabilities -Adapter $adapter -CandidateId 'fake-android-guest'
if (-not $capabilities.success -or $capabilities.capabilities.guestBoot -ne 'unknown' -or -not $capabilities.isSimulation) {
    throw 'Capability reporting failed or did not identify simulated results.'
}

$backendStart = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'fake-qemu-backend'
if ($backendStart.success -or $backendStart.code -ne 'UNSUPPORTED_TARGET_KIND') {
    throw 'A backend-only candidate must not be started as an Android guest.'
}
$unknown = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'missing-guest'
if ($unknown.success -or $unknown.code -ne 'UNKNOWN_CANDIDATE') {
    throw 'Unknown candidate was not rejected.'
}
$invalidInput = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId ''
if ($invalidInput.success -or $invalidInput.code -ne 'INVALID_INPUT') {
    throw 'Empty candidate ID was not rejected.'
}

$started = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'fake-android-guest'
if (-not $started.success -or $started.state -ne 'running' -or -not $started.isSimulation -or $state.starts -ne 1) {
    throw 'Fake start did not return an explicit simulated running state.'
}
$startedAgain = Start-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'fake-android-guest'
if ($startedAgain.success -or $startedAgain.code -ne 'INVALID_TRANSITION') {
    throw 'Repeated start did not return the stable invalid-transition result.'
}

$stopped = Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'fake-android-guest'
if (-not $stopped.success -or $stopped.state -ne 'stopped' -or -not $stopped.isSimulation -or $state.stops -ne 1) {
    throw 'Fake stop did not return an explicit simulated stopped state.'
}
$stoppedAgain = Stop-AndroidDesktopLiteRuntime -Adapter $adapter -CandidateId 'fake-android-guest'
if ($stoppedAgain.success -or $stoppedAgain.code -ne 'INVALID_TRANSITION') {
    throw 'Repeated stop did not return the stable invalid-transition result.'
}

$throwingStart = { param($candidate) throw 'synthetic private exception text' }.GetNewClosure()
$throwingAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-throwing-adapter' -Mode Simulation -Enumerate $enumerate -GetCapabilities $getCapabilities -Start $throwingStart -Stop $stop
$failed = Start-AndroidDesktopLiteRuntime -Adapter $throwingAdapter -CandidateId 'fake-android-guest'
if ($failed.success -or $failed.code -ne 'ADAPTER_FAILURE' -or ($failed | ConvertTo-Json -Compress) -match 'synthetic private exception text') {
    throw 'Adapter failure was not safely normalized.'
}

$invalidCapabilities = { param($candidate) return @{ guestBoot = 'maybe' } }.GetNewClosure()
$invalidAdapter = New-AndroidDesktopLiteRuntimeAdapter -AdapterId 'fake-invalid-adapter' -Mode Simulation -Enumerate $enumerate -GetCapabilities $invalidCapabilities -Start $start -Stop $stop
$badReport = Get-AndroidDesktopLiteRuntimeCapabilities -Adapter $invalidAdapter -CandidateId 'fake-android-guest'
if ($badReport.success -or $badReport.code -ne 'INVALID_ADAPTER_RESPONSE') {
    throw 'Invalid capability state was not rejected.'
}

Write-Output 'PASS: simulated adapter enumerates guests/backends, reports capabilities, enforces transitions, rejects unknown targets, and normalizes failures.'
