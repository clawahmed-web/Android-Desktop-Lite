Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteDiagnosticValue {
    param([object]$InputObject, [string]$Name)
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) {
            $value = $InputObject[$Name]
            if ($value -is [System.Array] -or $value -is [System.Collections.IDictionary]) { return ,$value }
            return $value
        }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    $value = $property.Value
    if ($value -is [System.Array] -or $value -is [System.Collections.IDictionary]) { return ,$value }
    return $value
}

function Add-AndroidDesktopLiteUnknownField {
    param([System.Collections.Generic.SortedSet[string]]$UnknownFields, [string]$Path)
    if (-not [string]::IsNullOrWhiteSpace($Path)) { [void]$UnknownFields.Add($Path) }
}

function ConvertTo-AndroidDesktopLiteSafeLabel {
    param(
        [object]$Value,
        [string]$Path,
        [System.Collections.Generic.SortedSet[string]]$UnknownFields,
        [ValidateSet('hardware','operatingSystem','architecture','featureState','version')][string]$Kind = 'hardware'
    )
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value)) {
        Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
        return $null
    }

    $text = $Value.Trim()
    $valid = switch ($Kind) {
        'operatingSystem' { $text -match '^Microsoft Windows NT \d{1,2}\.\d{1,3}\.\d{1,6}\.\d{1,6}$' }
        'architecture' { $text -match '^(X64|X86|Arm|Arm64)$' }
        'featureState' { $text -in @('Enabled','Disabled','EnablePending','DisablePending','DisabledWithPayloadRemoved','PartiallyInstalled','Removed','Unknown') }
        'version' { $text -match '^[A-Za-z0-9][A-Za-z0-9 ._()+-]{0,79}$' }
        default { $text -match '^[A-Za-z0-9][A-Za-z0-9 ._()+-]{0,119}$' }
    }
    if (-not $valid -or $text -match '(?i)(password|passwd|secret|token|credential|bearer|@|[\\/])') {
        Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
        return $null
    }
    return $text
}

function ConvertTo-AndroidDesktopLiteSafeInteger {
    param(
        [object]$Value,
        [string]$Path,
        [System.Collections.Generic.SortedSet[string]]$UnknownFields,
        [long]$Minimum = 0
    )
    if ($null -eq $Value -or $Value -is [bool] -or
        ($Value -isnot [byte] -and $Value -isnot [int16] -and $Value -isnot [int] -and
         $Value -isnot [long] -and $Value -isnot [uint16] -and $Value -isnot [uint32] -and
         $Value -isnot [uint64] -and $Value -isnot [decimal])) {
        Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
        return $null
    }
    try {
        $number = [decimal]$Value
        if ($number -lt $Minimum -or $number -ne [decimal]::Truncate($number) -or $number -gt [long]::MaxValue) {
            Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
            return $null
        }
        return [long]$number
    }
    catch {
        Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
        return $null
    }
}

function ConvertTo-AndroidDesktopLiteSafeBoolean {
    param([object]$Value, [string]$Path, [System.Collections.Generic.SortedSet[string]]$UnknownFields)
    if ($Value -isnot [bool]) {
        Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
        return $null
    }
    return $Value
}

function Test-AndroidDesktopLiteToolDetected {
    param([object]$Value, [string]$Path, [System.Collections.Generic.SortedSet[string]]$UnknownFields)
    if ($null -eq $Value) { return $false }
    if ($Value -is [string] -and -not [string]::IsNullOrWhiteSpace($Value)) { return $true }
    Add-AndroidDesktopLiteUnknownField $UnknownFields $Path
    return $null
}

function ConvertTo-AndroidDesktopLiteSafeDiagnosticReport {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Report)

    $sourceVersion = Get-AndroidDesktopLiteDiagnosticValue $Report 'schemaVersion'
    if ($sourceVersion -isnot [int] -and $sourceVersion -isnot [long]) {
        throw 'The source capability report must use integer schemaVersion 1.'
    }
    if ($sourceVersion -ne 1) {
        throw 'The source capability report schemaVersion is unsupported.'
    }

    $unknownFields = [System.Collections.Generic.SortedSet[string]]::new([StringComparer]::Ordinal)
    $sourceHost = Get-AndroidDesktopLiteDiagnosticValue $Report 'host'
    if ($null -eq $sourceHost) { $sourceHost = [ordered]@{} }

    $operatingSystem = ConvertTo-AndroidDesktopLiteSafeLabel (Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'operatingSystem') 'host.operatingSystem' $unknownFields 'operatingSystem'
    $windowsBuild = ConvertTo-AndroidDesktopLiteSafeInteger (Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'windowsBuild') 'host.windowsBuild' $unknownFields 0
    $architecture = ConvertTo-AndroidDesktopLiteSafeLabel (Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'osArchitecture') 'host.osArchitecture' $unknownFields 'architecture'

    $sourceCpu = Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'cpu'
    $cpuModel = ConvertTo-AndroidDesktopLiteSafeLabel (Get-AndroidDesktopLiteDiagnosticValue $sourceCpu 'model') 'host.cpu.model' $unknownFields 'hardware'
    $processorCount = ConvertTo-AndroidDesktopLiteSafeInteger (Get-AndroidDesktopLiteDiagnosticValue $sourceCpu 'logicalProcessorCount') 'host.cpu.logicalProcessorCount' $unknownFields 1
    $memory = ConvertTo-AndroidDesktopLiteSafeInteger (Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'physicalMemoryBytes') 'host.physicalMemoryBytes' $unknownFields 1

    $sourceVirtualization = Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'virtualization'
    $firmware = ConvertTo-AndroidDesktopLiteSafeBoolean (Get-AndroidDesktopLiteDiagnosticValue $sourceVirtualization 'firmwareEnabled') 'host.virtualization.firmwareEnabled' $unknownFields
    $hypervisor = ConvertTo-AndroidDesktopLiteSafeBoolean (Get-AndroidDesktopLiteDiagnosticValue $sourceVirtualization 'hypervisorPresent') 'host.virtualization.hypervisorPresent' $unknownFields
    $whpx = ConvertTo-AndroidDesktopLiteSafeLabel (Get-AndroidDesktopLiteDiagnosticValue $sourceVirtualization 'windowsHypervisorPlatformState') 'host.virtualization.windowsHypervisorPlatformState' $unknownFields 'featureState'

    $sourceGpu = Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'gpuAdapters'
    $gpuAdapters = $null
    if ($null -eq $sourceGpu) {
        Add-AndroidDesktopLiteUnknownField $unknownFields 'host.gpuAdapters'
    }
    elseif ($sourceGpu -isnot [System.Collections.IEnumerable] -or $sourceGpu -is [string] -or $sourceGpu -is [System.Collections.IDictionary]) {
        Add-AndroidDesktopLiteUnknownField $unknownFields 'host.gpuAdapters'
    }
    else {
        $safeAdapters = [System.Collections.Generic.List[object]]::new()
        $index = 0
        foreach ($adapter in $sourceGpu) {
            $prefix = "host.gpuAdapters[$index]"
            $safeAdapters.Add([ordered]@{
                name = ConvertTo-AndroidDesktopLiteSafeLabel (Get-AndroidDesktopLiteDiagnosticValue $adapter 'name') "$prefix.name" $unknownFields 'hardware'
                driverVersion = ConvertTo-AndroidDesktopLiteSafeLabel (Get-AndroidDesktopLiteDiagnosticValue $adapter 'driverVersion') "$prefix.driverVersion" $unknownFields 'version'
                adapterRamBytes = ConvertTo-AndroidDesktopLiteSafeInteger (Get-AndroidDesktopLiteDiagnosticValue $adapter 'adapterRamBytes') "$prefix.adapterRamBytes" $unknownFields 0
            })
            $index++
        }
        [object[]]$gpuAdapters = $safeAdapters.ToArray()
    }

    $sourceTools = Get-AndroidDesktopLiteDiagnosticValue $sourceHost 'androidTools'
    $safeTools = [ordered]@{
        adbDetected = Test-AndroidDesktopLiteToolDetected (Get-AndroidDesktopLiteDiagnosticValue $sourceTools 'adb') 'host.androidTools.adb' $unknownFields
        emulatorDetected = Test-AndroidDesktopLiteToolDetected (Get-AndroidDesktopLiteDiagnosticValue $sourceTools 'emulator') 'host.androidTools.emulator' $unknownFields
        sdkmanagerDetected = Test-AndroidDesktopLiteToolDetected (Get-AndroidDesktopLiteDiagnosticValue $sourceTools 'sdkmanager') 'host.androidTools.sdkmanager' $unknownFields
        avdmanagerDetected = Test-AndroidDesktopLiteToolDetected (Get-AndroidDesktopLiteDiagnosticValue $sourceTools 'avdmanager') 'host.androidTools.avdmanager' $unknownFields
    }

    [string[]]$unknownFieldValues = @($unknownFields)
    return [ordered]@{
        reportVersion = 1
        sourceSchemaVersion = 1
        createdAtUtc = [DateTime]::UtcNow.ToString('o')
        host = [ordered]@{
            operatingSystem = $operatingSystem
            windowsBuild = $windowsBuild
            osArchitecture = $architecture
            cpu = [ordered]@{ model = $cpuModel; logicalProcessorCount = $processorCount }
            physicalMemoryBytes = $memory
            virtualization = [ordered]@{
                firmwareEnabled = $firmware
                hypervisorPresent = $hypervisor
                windowsHypervisorPlatformState = $whpx
            }
            gpuAdapters = $gpuAdapters
            androidTools = $safeTools
        }
        unknownFields = $unknownFieldValues
    }
}

Export-ModuleMember -Function ConvertTo-AndroidDesktopLiteSafeDiagnosticReport
