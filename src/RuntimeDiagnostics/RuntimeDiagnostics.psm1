Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteDiagnosticProperty {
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

function New-AndroidDesktopLiteStartupDiagnostic {
    param(
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [Parameter(Mandatory)][string]$Message,
        [Parameter(Mandatory)][string]$NextAction,
        [bool]$KnownCode = $false,
        [bool]$Success = $false
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = 'map-startup-diagnostic'
        success = $Success
        code = $Code
        state = $State
        knownCode = $KnownCode
        message = $Message
        nextAction = $NextAction
    }
}

function Get-AndroidDesktopLiteStartupDiagnosticCatalog {
    $catalog = @{}
    $catalog['RUNTIME_NOT_SELECTED'] = @{ code = 'RUNTIME_NOT_SELECTED'; message = 'No approved runtime is selected.'; nextAction = 'Review the runtime source and license status before choosing a runtime.' }
    foreach ($sourceCode in @('INVALID_RUNTIME_ROOT', 'INVALID_EXECUTABLE_PATH', 'INVALID_GUEST_IMAGE_ROOT', 'INVALID_GUEST_IMAGE_PATH', 'INVALID_WORKING_DIRECTORY')) {
        $catalog[$sourceCode] = @{ code = 'INVALID_RUNTIME_CONFIGURATION'; message = 'The selected runtime configuration could not be validated.'; nextAction = 'Review the selected runtime and image folders, then validate the configuration again.' }
    }
    foreach ($sourceCode in @('EXECUTABLE_OUTSIDE_RUNTIME_ROOT', 'WORKING_DIRECTORY_OUTSIDE_RUNTIME_ROOT', 'GUEST_IMAGE_OUTSIDE_SELECTED_ROOT', 'PATH_NOT_LOCAL', 'PATH_TRAVERSAL', 'REPARSE_POINT_NOT_ALLOWED')) {
        $catalog[$sourceCode] = @{ code = 'UNSAFE_PATH'; message = 'A selected path is outside the allowed local location.'; nextAction = 'Choose a local path inside the approved runtime or image root.' }
    }
    foreach ($sourceCode in @('UNSUPPORTED_ARGUMENT', 'INVALID_ARGUMENT_ALLOWLIST')) {
        $catalog[$sourceCode] = @{ code = 'UNSUPPORTED_ARGUMENT'; message = 'The runtime arguments are not supported by the selected adapter.'; nextAction = 'Remove unsupported tokens using options documented for the selected adapter.' }
    }
    $catalog['PERMISSION_DENIED'] = @{ code = 'ACCESS_DENIED'; message = 'The runtime could not access a required user-selected resource.'; nextAction = 'Choose a location available to your account and review its permissions.' }
    $catalog['RESOURCE_UNAVAILABLE'] = @{ code = 'RESOURCE_UNAVAILABLE'; message = 'The host does not currently meet the selected runtime resource needs.'; nextAction = 'Close optional apps or choose a less demanding supported profile.' }
    foreach ($sourceCode in @('ADAPTER_FAILURE', 'INVALID_ADAPTER_RESPONSE', 'SIMULATED_START_FAILURE')) {
        $catalog[$sourceCode] = @{ code = 'START_FAILED'; message = 'The runtime adapter did not complete startup.'; nextAction = 'Review the runtime configuration and retry only after its source, license, and validation checks pass.' }
    }
    $catalog['OBSERVATION_TIMEOUT'] = @{
        code = 'START_TIMEOUT'
        message = 'The adapter could not confirm Android was ready before the startup deadline.'
        nextAction = 'Check the selected instance and confirm it has stopped before retrying.'
    }
    return $catalog
}

function Resolve-AndroidDesktopLiteStartupDiagnostic {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowNull()][object]$Request)

    $invalidMessage = 'The diagnostic request could not be interpreted safely.'
    $genericNextAction = 'Review the runtime configuration and try again.'
    if ($null -eq $Request) {
        return New-AndroidDesktopLiteStartupDiagnostic -Code 'INVALID_DIAGNOSTIC_INPUT' -State 'blocked' -Message $invalidMessage -NextAction $genericNextAction
    }
    if ($Request -is [System.Collections.IDictionary]) {
        $propertyNames = @($Request.Keys | ForEach-Object { [string]$_ })
    }
    else {
        $propertyNames = @($Request.PSObject.Properties | ForEach-Object { [string]$_.Name })
    }
    $requiredNames = @('schemaVersion', 'failureCode')
    if ($propertyNames.Count -ne $requiredNames.Count -or
        @($propertyNames | Where-Object { $_ -cnotin $requiredNames }).Count -gt 0 -or
        @($requiredNames | Where-Object { $_ -cnotin $propertyNames }).Count -gt 0) {
        return New-AndroidDesktopLiteStartupDiagnostic -Code 'INVALID_DIAGNOSTIC_INPUT' -State 'blocked' -Message $invalidMessage -NextAction $genericNextAction
    }
    $version = Get-AndroidDesktopLiteDiagnosticProperty -InputObject $Request -Name 'schemaVersion'
    $failureCode = Get-AndroidDesktopLiteDiagnosticProperty -InputObject $Request -Name 'failureCode'
    if ($version -isnot [int] -or $version -ne 1 -or $failureCode -isnot [string] -or
        $failureCode -notmatch '^[A-Z][A-Z0-9_]{1,63}$') {
        return New-AndroidDesktopLiteStartupDiagnostic -Code 'INVALID_DIAGNOSTIC_INPUT' -State 'blocked' -Message $invalidMessage -NextAction $genericNextAction
    }

    $catalog = Get-AndroidDesktopLiteStartupDiagnosticCatalog
    if (-not $catalog.ContainsKey($failureCode)) {
        return New-AndroidDesktopLiteStartupDiagnostic -Code 'UNKNOWN_STARTUP_FAILURE' -State 'unknown' -Message 'The runtime could not start for an unclassified reason.' -NextAction 'Review the runtime configuration and collect a privacy-safe diagnostic report.' -Success $true
    }
    $diagnostic = $catalog[$failureCode]
    return New-AndroidDesktopLiteStartupDiagnostic -Code $diagnostic.code -State 'reported' -Message $diagnostic.message -NextAction $diagnostic.nextAction -KnownCode $true -Success $true
}

Export-ModuleMember -Function @('Resolve-AndroidDesktopLiteStartupDiagnostic')
