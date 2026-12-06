Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteAdbSelectionProperty {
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
    if ($property.Value -is [array]) { return ,$property.Value }
    return $property.Value
}

function New-AndroidDesktopLiteAdbEndpointPolicyResult {
    param(
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [bool]$Success = $false,
        [AllowNull()][string]$Endpoint = $null,
        [bool]$UserSelected = $false
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = 'validate-adb-endpoint-selection'
        success = $Success
        code = $Code
        state = $State
        endpoint = $Endpoint
        userSelected = $UserSelected
        queryPerformed = $false
        networkAccessed = $false
    }
}

function Test-AndroidDesktopLiteAdbEndpointSelection {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowNull()][object]$Selection)

    if ($null -eq $Selection) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_SELECTION' -State 'blocked'
    }
    if ($Selection -is [System.Collections.IDictionary]) {
        $names = @($Selection.Keys | ForEach-Object { [string]$_ })
    }
    else {
        $names = @($Selection.PSObject.Properties | ForEach-Object { [string]$_.Name })
    }
    $requiredNames = @('schemaVersion', 'userSelected', 'endpoint')
    if ($names.Count -ne $requiredNames.Count -or
        @($names | Where-Object { $_ -cnotin $requiredNames }).Count -gt 0 -or
        @($requiredNames | Where-Object { $_ -cnotin $names }).Count -gt 0) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_SELECTION' -State 'blocked'
    }
    $version = Get-AndroidDesktopLiteAdbSelectionProperty -InputObject $Selection -Name 'schemaVersion'
    $userSelected = Get-AndroidDesktopLiteAdbSelectionProperty -InputObject $Selection -Name 'userSelected'
    $endpointText = Get-AndroidDesktopLiteAdbSelectionProperty -InputObject $Selection -Name 'endpoint'
    if ($version -isnot [int] -or $version -ne 1 -or $userSelected -isnot [bool] -or $endpointText -isnot [string]) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_SELECTION' -State 'blocked'
    }
    if (-not $userSelected) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'SELECTION_REQUIRED' -State 'blocked'
    }
    if ([string]::IsNullOrWhiteSpace($endpointText)) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_ENDPOINT' -State 'blocked' -UserSelected $true
    }

    $match = [regex]::Match($endpointText, '^(?<host>(?:[0-9]{1,3}\.){3}[0-9]{1,3}):(?<port>[0-9]{1,5})$')
    if (-not $match.Success) {
        $match = [regex]::Match($endpointText, '^\[(?<host>[0-9A-Fa-f:]+)\]:(?<port>[0-9]{1,5})$')
    }
    if (-not $match.Success) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_ENDPOINT' -State 'blocked' -UserSelected $true
    }

    $hostText = $match.Groups['host'].Value
    $portText = $match.Groups['port'].Value
    [int]$port = 0
    if (-not [int]::TryParse($portText, [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_PORT' -State 'blocked' -UserSelected $true
    }

    [System.Net.IPAddress]$address = $null
    if (-not [System.Net.IPAddress]::TryParse($hostText, [ref]$address)) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'INVALID_ENDPOINT' -State 'blocked' -UserSelected $true
    }
    if ($address.Equals([System.Net.IPAddress]::Any) -or $address.Equals([System.Net.IPAddress]::IPv6Any)) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'WILDCARD_ENDPOINT_NOT_ALLOWED' -State 'blocked' -UserSelected $true
    }
    if (-not [System.Net.IPAddress]::IsLoopback($address)) {
        return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'ENDPOINT_NOT_LOOPBACK' -State 'blocked' -UserSelected $true
    }

    if ($address.AddressFamily -eq 'InterNetworkV6') {
        $normalizedEndpoint = '[{0}]:{1}' -f $address.ToString().ToLowerInvariant(), $port
    }
    else {
        $normalizedEndpoint = '{0}:{1}' -f $address.ToString(), $port
    }
    return New-AndroidDesktopLiteAdbEndpointPolicyResult -Code 'OK' -State 'validated' -Success $true -Endpoint $normalizedEndpoint -UserSelected $true
}

Export-ModuleMember -Function @('Test-AndroidDesktopLiteAdbEndpointSelection')
