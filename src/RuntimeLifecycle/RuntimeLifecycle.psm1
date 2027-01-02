Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteLifecycleProperty {
    param(
        [Parameter(Mandatory)][AllowNull()][object]$InputObject,
        [Parameter(Mandatory)][string]$Name
    )
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return ,$InputObject[$Name] }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    return $property.Value
}

function Test-AndroidDesktopLiteLifecycleModel {
    param([AllowNull()][object]$Model)
    if ($null -eq $Model) { return $false }
    $version = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'schemaVersion'
    $simulationOnly = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'simulationOnly'
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not ($version -is [int] -and $version -eq 1 -and
        $simulationOnly -is [bool] -and $simulationOnly -and
        $instances -is [System.Collections.IDictionary])) {
        return $false
    }
    $validStates = @('stopped', 'start', 'running', 'stop-requested', 'failed')
    foreach ($entry in $instances.GetEnumerator()) {
        if ($entry.Key -isnot [string] -or
            $entry.Key -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*
    param(
        [Parameter(Mandatory)][string]$Operation,
        [AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [bool]$Success = $false,
        [AllowNull()][string]$SimulatedOutcome = $null
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = $Operation
        instanceId = $InstanceId
        success = $Success
        code = $Code
        state = $State
        simulationOnly = $true
        processStarted = $false
        processStopped = $false
        simulatedOutcome = $SimulatedOutcome
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleModel {
    [CmdletBinding()]
    param()
    $instances = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::Ordinal)
    return [pscustomobject]@{
        schemaVersion = 1
        simulationOnly = $true
        instances = $instances
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if ($instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INSTANCE_EXISTS' -State $instances[$InstanceId]
    }
    $instances.Add($InstanceId, 'stopped')
    return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'OK' -State 'stopped' -Success $true
}

function Get-AndroidDesktopLiteRuntimeLifecycleState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'OK' -State $instances[$InstanceId] -Success $true
}

function Invoke-AndroidDesktopLiteRuntimeLifecycleTransition {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Operation,
        [AllowNull()][AllowEmptyString()][string]$Outcome = $null
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    $validOperations = @('start', 'complete-start', 'request-stop', 'complete-stop', 'reset')
    if ($Operation -notin $validOperations) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OPERATION' -State $instances[$InstanceId]
    }
    $requiresOutcome = $Operation -in @('complete-start', 'complete-stop')
    if (($requiresOutcome -and $Outcome -notin @('success', 'failure')) -or
        (-not $requiresOutcome -and -not [string]::IsNullOrEmpty($Outcome))) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OUTCOME' -State $instances[$InstanceId]
    }

    $currentState = $instances[$InstanceId]
    $nextState = $null
    switch ($Operation) {
        'start' {
            if ($currentState -eq 'stopped') { $nextState = 'start' }
        }
        'complete-start' {
            if ($currentState -eq 'start') {
                if ($Outcome -eq 'success') { $nextState = 'running' } else { $nextState = 'failed' }
            }
        }
        'request-stop' {
            if ($currentState -eq 'running') { $nextState = 'stop-requested' }
        }
        'complete-stop' {
            if ($currentState -eq 'stop-requested') {
                if ($Outcome -eq 'success') { $nextState = 'stopped' } else { $nextState = 'failed' }
            }
        }
        'reset' {
            if ($currentState -eq 'failed') { $nextState = 'stopped' }
        }
    }
    if ($null -eq $nextState) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_TRANSITION' -State $currentState
    }
    $instances[$InstanceId] = $nextState
    $transitionSuccess = $true
    $resultCode = 'OK'
    if ($Outcome -eq 'failure') {
        $transitionSuccess = $false
        if ($Operation -eq 'complete-start') { $resultCode = 'SIMULATED_START_FAILURE' } else { $resultCode = 'SIMULATED_STOP_FAILURE' }
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code $resultCode -State $nextState -Success $transitionSuccess -SimulatedOutcome $Outcome
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteRuntimeLifecycleModel',
    'New-AndroidDesktopLiteRuntimeLifecycleInstance',
    'Get-AndroidDesktopLiteRuntimeLifecycleState',
    'Invoke-AndroidDesktopLiteRuntimeLifecycleTransition'
)
 -or
            $entry.Value -isnot [string] -or
            $entry.Value -notin $validStates) {
            return $false
        }
    }
    return $true
}

function New-AndroidDesktopLiteLifecycleResult {
    param(
        [Parameter(Mandatory)][string]$Operation,
        [AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [bool]$Success = $false,
        [AllowNull()][string]$SimulatedOutcome = $null
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = $Operation
        instanceId = $InstanceId
        success = $Success
        code = $Code
        state = $State
        simulationOnly = $true
        processStarted = $false
        processStopped = $false
        simulatedOutcome = $SimulatedOutcome
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleModel {
    [CmdletBinding()]
    param()
    $instances = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::Ordinal)
    return [pscustomobject]@{
        schemaVersion = 1
        simulationOnly = $true
        instances = $instances
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if ($instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INSTANCE_EXISTS' -State $instances[$InstanceId]
    }
    $instances.Add($InstanceId, 'stopped')
    return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'OK' -State 'stopped' -Success $true
}

function Get-AndroidDesktopLiteRuntimeLifecycleState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'OK' -State $instances[$InstanceId] -Success $true
}

function Invoke-AndroidDesktopLiteRuntimeLifecycleTransition {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Operation,
        [AllowNull()][AllowEmptyString()][string]$Outcome = $null
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    $validOperations = @('start', 'complete-start', 'request-stop', 'complete-stop', 'reset')
    if ($Operation -notin $validOperations) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OPERATION' -State $instances[$InstanceId]
    }
    $requiresOutcome = $Operation -in @('complete-start', 'complete-stop')
    if (($requiresOutcome -and $Outcome -notin @('success', 'failure')) -or
        (-not $requiresOutcome -and -not [string]::IsNullOrEmpty($Outcome))) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OUTCOME' -State $instances[$InstanceId]
    }

    $currentState = $instances[$InstanceId]
    $nextState = $null
    switch ($Operation) {
        'start' {
            if ($currentState -eq 'stopped') { $nextState = 'start' }
        }
        'complete-start' {
            if ($currentState -eq 'start') {
                if ($Outcome -eq 'success') { $nextState = 'running' } else { $nextState = 'failed' }
            }
        }
        'request-stop' {
            if ($currentState -eq 'running') { $nextState = 'stop-requested' }
        }
        'complete-stop' {
            if ($currentState -eq 'stop-requested') {
                if ($Outcome -eq 'success') { $nextState = 'stopped' } else { $nextState = 'failed' }
            }
        }
        'reset' {
            if ($currentState -eq 'failed') { $nextState = 'stopped' }
        }
    }
    if ($null -eq $nextState) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_TRANSITION' -State $currentState
    }
    $instances[$InstanceId] = $nextState
    $transitionSuccess = $true
    $resultCode = 'OK'
    if ($Outcome -eq 'failure') {
        $transitionSuccess = $false
        if ($Operation -eq 'complete-start') { $resultCode = 'SIMULATED_START_FAILURE' } else { $resultCode = 'SIMULATED_STOP_FAILURE' }
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code $resultCode -State $nextState -Success $transitionSuccess -SimulatedOutcome $Outcome
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteRuntimeLifecycleModel',
    'New-AndroidDesktopLiteRuntimeLifecycleInstance',
    'Get-AndroidDesktopLiteRuntimeLifecycleState',
    'Invoke-AndroidDesktopLiteRuntimeLifecycleTransition'
)
 -or
            $entry.Value -isnot [string] -or
            $entry.Value -notin $validStates) {
            return $false
        }
    }
    return $true
}

function New-AndroidDesktopLiteLifecycleResult {
    param(
        [Parameter(Mandatory)][string]$Operation,
        [AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [bool]$Success = $false,
        [AllowNull()][string]$SimulatedOutcome = $null
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = $Operation
        instanceId = $InstanceId
        success = $Success
        code = $Code
        state = $State
        simulationOnly = $true
        processStarted = $false
        processStopped = $false
        simulatedOutcome = $SimulatedOutcome
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleModel {
    [CmdletBinding()]
    param()
    $instances = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::Ordinal)
    return [pscustomobject]@{
        schemaVersion = 1
        simulationOnly = $true
        instances = $instances
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if ($instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INSTANCE_EXISTS' -State $instances[$InstanceId]
    }
    $instances.Add($InstanceId, 'stopped')
    return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'OK' -State 'stopped' -Success $true
}

function Get-AndroidDesktopLiteRuntimeLifecycleState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'OK' -State $instances[$InstanceId] -Success $true
}

function Invoke-AndroidDesktopLiteRuntimeLifecycleTransition {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Operation,
        [AllowNull()][AllowEmptyString()][string]$Outcome = $null
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    $validOperations = @('start', 'complete-start', 'request-stop', 'complete-stop', 'reset')
    if ($Operation -notin $validOperations) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OPERATION' -State $instances[$InstanceId]
    }
    $requiresOutcome = $Operation -in @('complete-start', 'complete-stop')
    if (($requiresOutcome -and $Outcome -notin @('success', 'failure')) -or
        (-not $requiresOutcome -and -not [string]::IsNullOrEmpty($Outcome))) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OUTCOME' -State $instances[$InstanceId]
    }

    $currentState = $instances[$InstanceId]
    $nextState = $null
    switch ($Operation) {
        'start' {
            if ($currentState -eq 'stopped') { $nextState = 'start' }
        }
        'complete-start' {
            if ($currentState -eq 'start') {
                if ($Outcome -eq 'success') { $nextState = 'running' } else { $nextState = 'failed' }
            }
        }
        'request-stop' {
            if ($currentState -eq 'running') { $nextState = 'stop-requested' }
        }
        'complete-stop' {
            if ($currentState -eq 'stop-requested') {
                if ($Outcome -eq 'success') { $nextState = 'stopped' } else { $nextState = 'failed' }
            }
        }
        'reset' {
            if ($currentState -eq 'failed') { $nextState = 'stopped' }
        }
    }
    if ($null -eq $nextState) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_TRANSITION' -State $currentState
    }
    $instances[$InstanceId] = $nextState
    $transitionSuccess = $true
    $resultCode = 'OK'
    if ($Outcome -eq 'failure') {
        $transitionSuccess = $false
        if ($Operation -eq 'complete-start') { $resultCode = 'SIMULATED_START_FAILURE' } else { $resultCode = 'SIMULATED_STOP_FAILURE' }
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code $resultCode -State $nextState -Success $transitionSuccess -SimulatedOutcome $Outcome
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteRuntimeLifecycleModel',
    'New-AndroidDesktopLiteRuntimeLifecycleInstance',
    'Get-AndroidDesktopLiteRuntimeLifecycleState',
    'Invoke-AndroidDesktopLiteRuntimeLifecycleTransition'
)
 -or
            $entry.Value -isnot [string] -or
            $entry.Value -notin $validStates) {
            return $false
        }
    }
    return $true
}

function New-AndroidDesktopLiteLifecycleResult {
    param(
        [Parameter(Mandatory)][string]$Operation,
        [AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [bool]$Success = $false,
        [AllowNull()][string]$SimulatedOutcome = $null
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = $Operation
        instanceId = $InstanceId
        success = $Success
        code = $Code
        state = $State
        simulationOnly = $true
        processStarted = $false
        processStopped = $false
        simulatedOutcome = $SimulatedOutcome
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleModel {
    [CmdletBinding()]
    param()
    $instances = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::Ordinal)
    return [pscustomobject]@{
        schemaVersion = 1
        simulationOnly = $true
        instances = $instances
    }
}

function New-AndroidDesktopLiteRuntimeLifecycleInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if ($instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'INSTANCE_EXISTS' -State $instances[$InstanceId]
    }
    $instances.Add($InstanceId, 'stopped')
    return New-AndroidDesktopLiteLifecycleResult -Operation 'create-instance' -InstanceId $InstanceId -Code 'OK' -State 'stopped' -Success $true
}

function Get-AndroidDesktopLiteRuntimeLifecycleState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation 'get-state' -InstanceId $InstanceId -Code 'OK' -State $instances[$InstanceId] -Success $true
}

function Invoke-AndroidDesktopLiteRuntimeLifecycleTransition {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowNull()][object]$Model,
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string]$InstanceId,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Operation,
        [AllowNull()][AllowEmptyString()][string]$Outcome = $null
    )
    if (-not (Test-AndroidDesktopLiteLifecycleModel -Model $Model)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_MODEL' -State 'unknown'
    }
    if ([string]::IsNullOrWhiteSpace($InstanceId) -or $InstanceId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_INPUT' -State 'unknown'
    }
    $instances = Get-AndroidDesktopLiteLifecycleProperty -InputObject $Model -Name 'instances'
    if (-not $instances.ContainsKey($InstanceId)) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'UNKNOWN_INSTANCE' -State 'unknown'
    }
    $validOperations = @('start', 'complete-start', 'request-stop', 'complete-stop', 'reset')
    if ($Operation -notin $validOperations) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OPERATION' -State $instances[$InstanceId]
    }
    $requiresOutcome = $Operation -in @('complete-start', 'complete-stop')
    if (($requiresOutcome -and $Outcome -notin @('success', 'failure')) -or
        (-not $requiresOutcome -and -not [string]::IsNullOrEmpty($Outcome))) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_OUTCOME' -State $instances[$InstanceId]
    }

    $currentState = $instances[$InstanceId]
    $nextState = $null
    switch ($Operation) {
        'start' {
            if ($currentState -eq 'stopped') { $nextState = 'start' }
        }
        'complete-start' {
            if ($currentState -eq 'start') {
                if ($Outcome -eq 'success') { $nextState = 'running' } else { $nextState = 'failed' }
            }
        }
        'request-stop' {
            if ($currentState -eq 'running') { $nextState = 'stop-requested' }
        }
        'complete-stop' {
            if ($currentState -eq 'stop-requested') {
                if ($Outcome -eq 'success') { $nextState = 'stopped' } else { $nextState = 'failed' }
            }
        }
        'reset' {
            if ($currentState -eq 'failed') { $nextState = 'stopped' }
        }
    }
    if ($null -eq $nextState) {
        return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code 'INVALID_TRANSITION' -State $currentState
    }
    $instances[$InstanceId] = $nextState
    $transitionSuccess = $true
    $resultCode = 'OK'
    if ($Outcome -eq 'failure') {
        $transitionSuccess = $false
        if ($Operation -eq 'complete-start') { $resultCode = 'SIMULATED_START_FAILURE' } else { $resultCode = 'SIMULATED_STOP_FAILURE' }
    }
    return New-AndroidDesktopLiteLifecycleResult -Operation $Operation -InstanceId $InstanceId -Code $resultCode -State $nextState -Success $transitionSuccess -SimulatedOutcome $Outcome
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteRuntimeLifecycleModel',
    'New-AndroidDesktopLiteRuntimeLifecycleInstance',
    'Get-AndroidDesktopLiteRuntimeLifecycleState',
    'Invoke-AndroidDesktopLiteRuntimeLifecycleTransition'
)
