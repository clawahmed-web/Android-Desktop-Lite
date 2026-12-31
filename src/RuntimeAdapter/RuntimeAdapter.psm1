Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteRuntimeProperty {
    param(
        [Parameter(Mandatory)][AllowNull()][object]$InputObject,
        [Parameter(Mandatory)][string]$Name
    )
    if ($null -eq $InputObject) { return $null }
    # Preserve collection types so a single-item array cannot pass a scalar check.
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return ,$InputObject[$Name] }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    return ,$property.Value
}

function Test-AndroidDesktopLiteRuntimeAdapter {
    param([object]$Adapter)
    if ($null -eq $Adapter) { return $false }
    $adapterId = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'adapterId')
    $mode = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'mode')
    if ($adapterId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$' -or $mode -notin @('Simulation', 'Runtime')) {
        return $false
    }
    foreach ($name in @('enumerate', 'getCapabilities', 'start', 'stop')) {
        if ((Get-AndroidDesktopLiteRuntimeProperty $Adapter $name) -isnot [scriptblock]) {
            return $false
        }
    }
    return $true
}

function New-AndroidDesktopLiteRuntimeResult {
    param(
        [string]$Operation,
        [string]$AdapterId = 'unknown',
        [bool]$IsSimulation = $false,
        [bool]$Success = $false,
        [string]$Code = 'ADAPTER_FAILURE',
        [string]$State = 'failed',
        [string]$CandidateId = $null,
        [object[]]$Candidates = @(),
        [System.Collections.IDictionary]$Capabilities = [ordered]@{}
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = $Operation
        adapterId = $AdapterId
        isSimulation = $IsSimulation
        success = $Success
        code = $Code
        state = $State
        candidateId = $CandidateId
        candidates = @($Candidates)
        capabilities = $Capabilities
    }
}

function New-AndroidDesktopLiteRuntimeAdapter {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-z0-9]+(?:-[a-z0-9]+)*$')][string]$AdapterId,
        [Parameter(Mandatory)][ValidateSet('Simulation', 'Runtime')][string]$Mode,
        [Parameter(Mandatory)][scriptblock]$Enumerate,
        [Parameter(Mandatory)][scriptblock]$GetCapabilities,
        [Parameter(Mandatory)][scriptblock]$Start,
        [Parameter(Mandatory)][scriptblock]$Stop,
        [scriptblock]$ObserveGuestState,
        [ValidateRange(1, 600000)][int]$StartTimeoutMilliseconds = 180000,
        [ValidateRange(1, 600000)][int]$StopTimeoutMilliseconds = 30000
    )
    return [pscustomobject]@{
        schemaVersion = 1
        adapterId = $AdapterId
        mode = $Mode
        enumerate = $Enumerate
        getCapabilities = $GetCapabilities
        start = $Start
        stop = $Stop
        observeGuestState = $ObserveGuestState
        startTimeoutMilliseconds = $StartTimeoutMilliseconds
        stopTimeoutMilliseconds = $StopTimeoutMilliseconds
    }
}

function Get-AndroidDesktopLiteRuntimeCandidates {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Adapter)

    if (-not (Test-AndroidDesktopLiteRuntimeAdapter $Adapter)) {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -Code 'INVALID_ADAPTER'
    }

    $adapterId = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'adapterId')
    $isSimulation = ([string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'mode') -eq 'Simulation')
    try {
        $enumerate = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'enumerate'
        $rawCandidates = @(& $enumerate)
    }
    catch {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'ADAPTER_FAILURE'
    }

    $candidates = [System.Collections.Generic.List[object]]::new()
    $seenIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($raw in $rawCandidates) {
        $rawId = Get-AndroidDesktopLiteRuntimeProperty $raw 'id'
        $rawName = Get-AndroidDesktopLiteRuntimeProperty $raw 'name'
        $rawKind = Get-AndroidDesktopLiteRuntimeProperty $raw 'kind'
        # Validate adapter-provided scalar types before conversion.
        if ($rawId -isnot [string] -or $rawName -isnot [string] -or $rawKind -isnot [string]) {
            return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE'
        }
        $id = $rawId
        $name = $rawName
        $kind = $rawKind
        if ($id -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$' -or $id.Length -gt 80 -or [string]::IsNullOrWhiteSpace($name) -or $name.Length -gt 120 -or $kind -notin @('guest', 'backend')) {
            return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE'
        }
        if (-not $seenIds.Add($id)) {
            return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE'
        }
        $candidates.Add([pscustomobject]@{ id = $id; name = $name; kind = $kind })
    }

    return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Success $true -Code 'OK' -State 'available' -Candidates $candidates.ToArray()
}

function Get-AndroidDesktopLiteRuntimeCandidate {
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId,
        [Parameter(Mandatory)][string]$Operation
    )
    if ([string]::IsNullOrWhiteSpace($CandidateId) -or $CandidateId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return [pscustomobject]@{ candidate = $null; error = (New-AndroidDesktopLiteRuntimeResult -Operation $Operation -Code 'INVALID_INPUT') }
    }
    $enumeration = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $Adapter
    if (-not $enumeration.success) {
        return [pscustomobject]@{ candidate = $null; error = (New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $enumeration.adapterId -IsSimulation $enumeration.isSimulation -Code $enumeration.code) }
    }
    $candidate = @($enumeration.candidates | Where-Object { [string]::Equals($_.id, $CandidateId, [System.StringComparison]::Ordinal) } | Select-Object -First 1)
    if ($candidate.Count -eq 0) {
        return [pscustomobject]@{ candidate = $null; error = (New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $enumeration.adapterId -IsSimulation $enumeration.isSimulation -Code 'UNKNOWN_CANDIDATE' -State 'unknown' -CandidateId $CandidateId) }
    }
    return [pscustomobject]@{ candidate = $candidate[0]; error = $null }
}

function Get-AndroidDesktopLiteRuntimeCapabilities {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId
    )
    if (-not (Test-AndroidDesktopLiteRuntimeAdapter $Adapter)) {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -Code 'INVALID_ADAPTER'
    }
    $resolved = Get-AndroidDesktopLiteRuntimeCandidate -Adapter $Adapter -CandidateId $CandidateId -Operation 'capabilities'
    if ($null -ne $resolved.error) { return $resolved.error }

    $adapterId = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'adapterId')
    $isSimulation = ([string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'mode') -eq 'Simulation')
    try {
        $getCapabilities = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'getCapabilities'
        $raw = @(& $getCapabilities $resolved.candidate)
    }
    catch {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'ADAPTER_FAILURE' -CandidateId $CandidateId
    }
    if ($raw.Count -ne 1 -or $raw[0] -isnot [System.Collections.IDictionary] -or $raw[0].Count -eq 0) {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
    }
    $capabilities = [ordered]@{}
    foreach ($key in $raw[0].Keys) {
        $value = [string]$raw[0][$key]
        if ([string]$key -notmatch '^[a-z][a-zA-Z0-9]*$' -or $value -notin @('supported', 'unsupported', 'unknown')) {
            return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
        }
        $capabilities[[string]$key] = $value
    }
    return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Success $true -Code 'OK' -State 'reported' -CandidateId $CandidateId -Capabilities $capabilities
}

function Read-AndroidDesktopLiteRuntimeObservation {
    param(
        [scriptblock]$ObserveGuestState,
        [object]$Candidate,
        [string]$CandidateId,
        [string]$Operation,
        [guid]$InstanceId,
        [int]$RemainingMilliseconds
    )

    try {
        $observation = @(& $ObserveGuestState $Candidate $Operation $InstanceId $RemainingMilliseconds 2>&1)
    }
    catch {
        return 'ADAPTER_FAILURE'
    }
    foreach ($item in $observation) {
        if ($item -is [System.Management.Automation.ErrorRecord]) { return 'ADAPTER_FAILURE' }
    }
    if ($observation.Count -ne 1) {
        return 'INVALID_ADAPTER_RESPONSE'
    }

    $observedCandidateId = Get-AndroidDesktopLiteRuntimeProperty $observation[0] 'candidateId'
    $observedInstanceId = Get-AndroidDesktopLiteRuntimeProperty $observation[0] 'instanceId'
    $observedState = Get-AndroidDesktopLiteRuntimeProperty $observation[0] 'state'
    if ($observedCandidateId -isnot [string] -or $observedCandidateId -cne $CandidateId -or
        $observedInstanceId -isnot [guid] -or $observedInstanceId -ne $InstanceId -or
        $observedState -isnot [string] -or $observedState -cnotin @('ready', 'exited', 'pending', 'unknown')) {
        return 'INVALID_ADAPTER_RESPONSE'
    }
    return $observedState
}

function Wait-AndroidDesktopLiteRuntimeObservation {
    param(
        [scriptblock]$ObserveGuestState,
        [object]$Candidate,
        [string]$CandidateId,
        [string]$Operation,
        [object]$Transition,
        [System.Diagnostics.Stopwatch]$Clock,
        [int]$TimeoutMilliseconds
    )

    $instanceId = Get-AndroidDesktopLiteRuntimeProperty $Transition 'instanceId'
    if ($instanceId -isnot [guid] -or $instanceId -eq [guid]::Empty) {
        return 'INVALID_ADAPTER_RESPONSE'
    }

    $expectedState = if ($Operation -eq 'start') { 'ready' } else { 'exited' }
    while ($true) {
        $remaining = $TimeoutMilliseconds - $Clock.ElapsedMilliseconds
        if ($remaining -le 0) { return 'OBSERVATION_TIMEOUT' }
        $observedState = Read-AndroidDesktopLiteRuntimeObservation -ObserveGuestState $ObserveGuestState `
            -Candidate $Candidate -CandidateId $CandidateId -Operation $Operation -InstanceId $instanceId `
            -RemainingMilliseconds $remaining

        # A late callback result cannot confirm success after the shared deadline.
        $remaining = $TimeoutMilliseconds - $Clock.ElapsedMilliseconds
        if ($remaining -le 0) { return 'OBSERVATION_TIMEOUT' }
        if ($observedState -ceq $expectedState) { return 'OK' }
        if ($observedState -eq 'INVALID_ADAPTER_RESPONSE') { return $observedState }
        if ($observedState -cne 'pending') { return 'ADAPTER_FAILURE' }

        Start-Sleep -Milliseconds ([int][Math]::Min(100, $remaining))
    }
}

function Invoke-AndroidDesktopLiteRuntimeTransition {
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId,
        [Parameter(Mandatory)][ValidateSet('start', 'stop')][string]$Operation
    )
    if (-not (Test-AndroidDesktopLiteRuntimeAdapter $Adapter)) {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -Code 'INVALID_ADAPTER'
    }
    $adapterId = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'adapterId')
    $isSimulation = ([string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'mode') -eq 'Simulation')
    $observeGuestState = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'observeGuestState'
    if (-not $isSimulation) {
        if ($Operation -eq 'start') {
            $timeout = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'startTimeoutMilliseconds'
            if ($null -eq $timeout) { $timeout = 180000 }
        }
        else {
            $timeout = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'stopTimeoutMilliseconds'
            if ($null -eq $timeout) { $timeout = 30000 }
        }
        if ($observeGuestState -isnot [scriptblock] -or $timeout -isnot [int] -or $timeout -lt 1 -or $timeout -gt 600000) {
            return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -Code 'INVALID_ADAPTER' -CandidateId $CandidateId
        }
    }

    $resolved = Get-AndroidDesktopLiteRuntimeCandidate -Adapter $Adapter -CandidateId $CandidateId -Operation $Operation
    if ($null -ne $resolved.error) { return $resolved.error }
    if ($resolved.candidate.kind -ne 'guest') {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'UNSUPPORTED_TARGET_KIND' -CandidateId $CandidateId
    }

    try {
        $callback = Get-AndroidDesktopLiteRuntimeProperty $Adapter $Operation
        if ($isSimulation) {
            $raw = @(& $callback $resolved.candidate)
        }
        else {
            $clock = [System.Diagnostics.Stopwatch]::StartNew()
            $raw = @(& $callback $resolved.candidate $timeout)
        }
    }
    catch {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'ADAPTER_FAILURE' -CandidateId $CandidateId
    }
    if ($raw.Count -ne 1) {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
    }
    $success = Get-AndroidDesktopLiteRuntimeProperty $raw[0] 'success'
    $code = [string](Get-AndroidDesktopLiteRuntimeProperty $raw[0] 'code')
    $state = [string](Get-AndroidDesktopLiteRuntimeProperty $raw[0] 'state')
    $validStates = @('running', 'stopped', 'failed', 'unknown')
    if ($success -isnot [bool] -or $state -notin $validStates -or
        ($success -and ($code -ne 'OK' -or $state -ne $(if ($Operation -eq 'start') { 'running' } else { 'stopped' }))) -or
        (-not $success -and $code -notin @('ADAPTER_FAILURE', 'INVALID_TRANSITION'))) {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
    }
    if ($success -and -not $isSimulation) {
        $observationCode = Wait-AndroidDesktopLiteRuntimeObservation -ObserveGuestState $observeGuestState `
            -Candidate $resolved.candidate -CandidateId $CandidateId -Operation $Operation -Transition $raw[0] `
            -Clock $clock -TimeoutMilliseconds $timeout
        if ($observationCode -ne 'OK') {
            return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId `
                -Code $observationCode -State 'unknown' -CandidateId $CandidateId
        }
    }
    return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Success $success -Code $code -State $state -CandidateId $CandidateId
}

function Start-AndroidDesktopLiteRuntime {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId
    )
    return Invoke-AndroidDesktopLiteRuntimeTransition -Adapter $Adapter -CandidateId $CandidateId -Operation 'start'
}

function Stop-AndroidDesktopLiteRuntime {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId
    )
    return Invoke-AndroidDesktopLiteRuntimeTransition -Adapter $Adapter -CandidateId $CandidateId -Operation 'stop'
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteRuntimeAdapter',
    'Get-AndroidDesktopLiteRuntimeCandidates',
    'Get-AndroidDesktopLiteRuntimeCapabilities',
    'Start-AndroidDesktopLiteRuntime',
    'Stop-AndroidDesktopLiteRuntime'
)
 -or
            [string]::IsNullOrWhiteSpace($name) -or
            $kind -notin @('guest', 'backend') -or
            -not $seenIds.Add($id)) {
            return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE'
        }
        $candidates.Add([pscustomobject]@{ id = $id; name = $name; kind = $kind })
    }
    return New-AndroidDesktopLiteRuntimeResult -Operation 'enumerate' -AdapterId $adapterId -IsSimulation $isSimulation -Success $true -Code 'OK' -State 'available' -Candidates $candidates.ToArray()
}

function Get-AndroidDesktopLiteRuntimeCandidate {
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId,
        [Parameter(Mandatory)][string]$Operation
    )
    if ([string]::IsNullOrWhiteSpace($CandidateId) -or $CandidateId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return [pscustomobject]@{ candidate = $null; error = (New-AndroidDesktopLiteRuntimeResult -Operation $Operation -Code 'INVALID_INPUT') }
    }
    $enumeration = Get-AndroidDesktopLiteRuntimeCandidates -Adapter $Adapter
    if (-not $enumeration.success) {
        return [pscustomobject]@{ candidate = $null; error = (New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $enumeration.adapterId -IsSimulation $enumeration.isSimulation -Code $enumeration.code) }
    }
    $candidate = @($enumeration.candidates | Where-Object { [string]::Equals($_.id, $CandidateId, [System.StringComparison]::Ordinal) } | Select-Object -First 1)
    if ($candidate.Count -eq 0) {
        return [pscustomobject]@{ candidate = $null; error = (New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $enumeration.adapterId -IsSimulation $enumeration.isSimulation -Code 'UNKNOWN_CANDIDATE' -State 'unknown' -CandidateId $CandidateId) }
    }
    return [pscustomobject]@{ candidate = $candidate[0]; error = $null }
}

function Get-AndroidDesktopLiteRuntimeCapabilities {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId
    )
    if (-not (Test-AndroidDesktopLiteRuntimeAdapter $Adapter)) {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -Code 'INVALID_ADAPTER'
    }
    $resolved = Get-AndroidDesktopLiteRuntimeCandidate -Adapter $Adapter -CandidateId $CandidateId -Operation 'capabilities'
    if ($null -ne $resolved.error) { return $resolved.error }

    $adapterId = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'adapterId')
    $isSimulation = ([string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'mode') -eq 'Simulation')
    try {
        $getCapabilities = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'getCapabilities'
        $raw = @(& $getCapabilities $resolved.candidate)
    }
    catch {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'ADAPTER_FAILURE' -CandidateId $CandidateId
    }
    if ($raw.Count -ne 1 -or $raw[0] -isnot [System.Collections.IDictionary] -or $raw[0].Count -eq 0) {
        return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
    }
    $capabilities = [ordered]@{}
    foreach ($key in $raw[0].Keys) {
        $value = [string]$raw[0][$key]
        if ([string]$key -notmatch '^[a-z][a-zA-Z0-9]*$' -or $value -notin @('supported', 'unsupported', 'unknown')) {
            return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
        }
        $capabilities[[string]$key] = $value
    }
    return New-AndroidDesktopLiteRuntimeResult -Operation 'capabilities' -AdapterId $adapterId -IsSimulation $isSimulation -Success $true -Code 'OK' -State 'reported' -CandidateId $CandidateId -Capabilities $capabilities
}

function Read-AndroidDesktopLiteRuntimeObservation {
    param(
        [scriptblock]$ObserveGuestState,
        [object]$Candidate,
        [string]$CandidateId,
        [string]$Operation,
        [guid]$InstanceId,
        [int]$RemainingMilliseconds
    )

    try {
        $observation = @(& $ObserveGuestState $Candidate $Operation $InstanceId $RemainingMilliseconds 2>&1)
    }
    catch {
        return 'ADAPTER_FAILURE'
    }
    foreach ($item in $observation) {
        if ($item -is [System.Management.Automation.ErrorRecord]) { return 'ADAPTER_FAILURE' }
    }
    if ($observation.Count -ne 1) {
        return 'INVALID_ADAPTER_RESPONSE'
    }

    $observedCandidateId = Get-AndroidDesktopLiteRuntimeProperty $observation[0] 'candidateId'
    $observedInstanceId = Get-AndroidDesktopLiteRuntimeProperty $observation[0] 'instanceId'
    $observedState = Get-AndroidDesktopLiteRuntimeProperty $observation[0] 'state'
    if ($observedCandidateId -isnot [string] -or $observedCandidateId -cne $CandidateId -or
        $observedInstanceId -isnot [guid] -or $observedInstanceId -ne $InstanceId -or
        $observedState -isnot [string] -or $observedState -cnotin @('ready', 'exited', 'pending', 'unknown')) {
        return 'INVALID_ADAPTER_RESPONSE'
    }
    return $observedState
}

function Wait-AndroidDesktopLiteRuntimeObservation {
    param(
        [scriptblock]$ObserveGuestState,
        [object]$Candidate,
        [string]$CandidateId,
        [string]$Operation,
        [object]$Transition,
        [System.Diagnostics.Stopwatch]$Clock,
        [int]$TimeoutMilliseconds
    )

    $instanceId = Get-AndroidDesktopLiteRuntimeProperty $Transition 'instanceId'
    if ($instanceId -isnot [guid] -or $instanceId -eq [guid]::Empty) {
        return 'INVALID_ADAPTER_RESPONSE'
    }

    $expectedState = if ($Operation -eq 'start') { 'ready' } else { 'exited' }
    while ($true) {
        $remaining = $TimeoutMilliseconds - $Clock.ElapsedMilliseconds
        if ($remaining -le 0) { return 'OBSERVATION_TIMEOUT' }
        $observedState = Read-AndroidDesktopLiteRuntimeObservation -ObserveGuestState $ObserveGuestState `
            -Candidate $Candidate -CandidateId $CandidateId -Operation $Operation -InstanceId $instanceId `
            -RemainingMilliseconds $remaining

        # A late callback result cannot confirm success after the shared deadline.
        $remaining = $TimeoutMilliseconds - $Clock.ElapsedMilliseconds
        if ($remaining -le 0) { return 'OBSERVATION_TIMEOUT' }
        if ($observedState -ceq $expectedState) { return 'OK' }
        if ($observedState -eq 'INVALID_ADAPTER_RESPONSE') { return $observedState }
        if ($observedState -cne 'pending') { return 'ADAPTER_FAILURE' }

        Start-Sleep -Milliseconds ([int][Math]::Min(100, $remaining))
    }
}

function Invoke-AndroidDesktopLiteRuntimeTransition {
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId,
        [Parameter(Mandatory)][ValidateSet('start', 'stop')][string]$Operation
    )
    if (-not (Test-AndroidDesktopLiteRuntimeAdapter $Adapter)) {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -Code 'INVALID_ADAPTER'
    }
    $adapterId = [string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'adapterId')
    $isSimulation = ([string](Get-AndroidDesktopLiteRuntimeProperty $Adapter 'mode') -eq 'Simulation')
    $observeGuestState = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'observeGuestState'
    if (-not $isSimulation) {
        if ($Operation -eq 'start') {
            $timeout = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'startTimeoutMilliseconds'
            if ($null -eq $timeout) { $timeout = 180000 }
        }
        else {
            $timeout = Get-AndroidDesktopLiteRuntimeProperty $Adapter 'stopTimeoutMilliseconds'
            if ($null -eq $timeout) { $timeout = 30000 }
        }
        if ($observeGuestState -isnot [scriptblock] -or $timeout -isnot [int] -or $timeout -lt 1 -or $timeout -gt 600000) {
            return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -Code 'INVALID_ADAPTER' -CandidateId $CandidateId
        }
    }

    $resolved = Get-AndroidDesktopLiteRuntimeCandidate -Adapter $Adapter -CandidateId $CandidateId -Operation $Operation
    if ($null -ne $resolved.error) { return $resolved.error }
    if ($resolved.candidate.kind -ne 'guest') {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'UNSUPPORTED_TARGET_KIND' -CandidateId $CandidateId
    }

    try {
        $callback = Get-AndroidDesktopLiteRuntimeProperty $Adapter $Operation
        if ($isSimulation) {
            $raw = @(& $callback $resolved.candidate)
        }
        else {
            $clock = [System.Diagnostics.Stopwatch]::StartNew()
            $raw = @(& $callback $resolved.candidate $timeout)
        }
    }
    catch {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'ADAPTER_FAILURE' -CandidateId $CandidateId
    }
    if ($raw.Count -ne 1) {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
    }
    $success = Get-AndroidDesktopLiteRuntimeProperty $raw[0] 'success'
    $code = [string](Get-AndroidDesktopLiteRuntimeProperty $raw[0] 'code')
    $state = [string](Get-AndroidDesktopLiteRuntimeProperty $raw[0] 'state')
    $validStates = @('running', 'stopped', 'failed', 'unknown')
    if ($success -isnot [bool] -or $state -notin $validStates -or
        ($success -and ($code -ne 'OK' -or $state -ne $(if ($Operation -eq 'start') { 'running' } else { 'stopped' }))) -or
        (-not $success -and $code -notin @('ADAPTER_FAILURE', 'INVALID_TRANSITION'))) {
        return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Code 'INVALID_ADAPTER_RESPONSE' -CandidateId $CandidateId
    }
    if ($success -and -not $isSimulation) {
        $observationCode = Wait-AndroidDesktopLiteRuntimeObservation -ObserveGuestState $observeGuestState `
            -Candidate $resolved.candidate -CandidateId $CandidateId -Operation $Operation -Transition $raw[0] `
            -Clock $clock -TimeoutMilliseconds $timeout
        if ($observationCode -ne 'OK') {
            return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId `
                -Code $observationCode -State 'unknown' -CandidateId $CandidateId
        }
    }
    return New-AndroidDesktopLiteRuntimeResult -Operation $Operation -AdapterId $adapterId -IsSimulation $isSimulation -Success $success -Code $code -State $state -CandidateId $CandidateId
}

function Start-AndroidDesktopLiteRuntime {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId
    )
    return Invoke-AndroidDesktopLiteRuntimeTransition -Adapter $Adapter -CandidateId $CandidateId -Operation 'start'
}

function Stop-AndroidDesktopLiteRuntime {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Adapter,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$CandidateId
    )
    return Invoke-AndroidDesktopLiteRuntimeTransition -Adapter $Adapter -CandidateId $CandidateId -Operation 'stop'
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteRuntimeAdapter',
    'Get-AndroidDesktopLiteRuntimeCandidates',
    'Get-AndroidDesktopLiteRuntimeCapabilities',
    'Start-AndroidDesktopLiteRuntime',
    'Stop-AndroidDesktopLiteRuntime'
)
