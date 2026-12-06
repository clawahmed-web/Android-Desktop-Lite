Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteReportProperty {
    param([object]$InputObject, [string]$Name)
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { $value = $InputObject[$Name]; if ($value -is [System.Array] -or $value -is [System.Collections.IDictionary]) { return ,$value }; return $value }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    $value = $property.Value
    if ($value -is [System.Array] -or $value -is [System.Collections.IDictionary]) { return ,$value }
    return $value
}

function Test-AndroidDesktopLiteReportHasProperty {
    param([object]$InputObject, [string]$Name)
    if ($null -eq $InputObject) { return $false }
    if ($InputObject -is [System.Collections.IDictionary]) { return $InputObject.Contains($Name) }
    return $null -ne $InputObject.PSObject.Properties[$Name]
}

function Get-AndroidDesktopLiteReportPropertyNames {
    param([object]$InputObject)
    if ($InputObject -is [System.Collections.IDictionary]) { return @($InputObject.Keys | ForEach-Object { [string]$_ }) }
    if ($null -eq $InputObject) { return @() }
    return @($InputObject.PSObject.Properties | ForEach-Object { $_.Name })
}

function Test-AndroidDesktopLiteReportObject {
    param([object]$Value)
    return ($null -ne $Value -and ($Value -is [System.Collections.IDictionary] -or ($Value -isnot [string] -and $Value -isnot [System.Collections.IEnumerable])))
}

function Test-AndroidDesktopLiteReportArray {
    param([object]$Value)
    return ($null -ne $Value -and $Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary])
}

function Test-AndroidDesktopLiteReportInteger {
    param([object]$Value, [long]$Minimum)
    if ($null -eq $Value -or $Value -is [bool]) { return $false }
    if ($Value -isnot [byte] -and $Value -isnot [int16] -and $Value -isnot [int] -and $Value -isnot [long] -and $Value -isnot [uint16] -and $Value -isnot [uint32] -and $Value -isnot [uint64] -and $Value -isnot [decimal]) { return $false }
    try { return ([decimal]$Value -ge $Minimum -and [decimal]$Value -eq [decimal]::Truncate([decimal]$Value)) }
    catch { return $false }
}

function Test-AndroidDesktopLiteHostCapabilities {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Report,
        [Parameter(Mandatory)][object]$Schema
    )

    $errors = [System.Collections.Generic.List[string]]::new()
    $schemaProperties = Get-AndroidDesktopLiteReportProperty $Schema 'properties'
    $versionDefinition = Get-AndroidDesktopLiteReportProperty $schemaProperties 'schemaVersion'
    $schemaConst = Get-AndroidDesktopLiteReportProperty $versionDefinition 'const'
    if (-not (Test-AndroidDesktopLiteReportInteger $schemaConst 1) -or $schemaConst -ne 1) {
        $errors.Add('The supplied schema must define schemaVersion const 1.')
    }

    if (-not (Test-AndroidDesktopLiteReportObject $Report)) {
        $errors.Add('The report must be a JSON object.')
        return [pscustomobject]@{ isValid = $false; errors = @($errors.ToArray()) }
    }

    $topRequired = @('schemaVersion', 'capturedAtUtc', 'host', 'limitations')
    foreach ($name in $topRequired) {
        if (-not (Test-AndroidDesktopLiteReportHasProperty $Report $name)) { $errors.Add("Missing required property '$name'.") }
    }
    foreach ($name in (Get-AndroidDesktopLiteReportPropertyNames $Report)) {
        if ($name -notin $topRequired) { $errors.Add("Unexpected property '$name'.") }
    }
    $reportedVersion = Get-AndroidDesktopLiteReportProperty $Report 'schemaVersion'
    if (-not (Test-AndroidDesktopLiteReportInteger $reportedVersion 1) -or $reportedVersion -ne 1) { $errors.Add('schemaVersion must be the integer 1.') }

    $capturedAt = Get-AndroidDesktopLiteReportProperty $Report 'capturedAtUtc'
    $parsedTimestamp = [DateTimeOffset]::MinValue
    $isValidTimestamp = ($capturedAt -is [DateTime] -or $capturedAt -is [DateTimeOffset])
    if ($capturedAt -is [string]) {
        $isValidTimestamp = [DateTimeOffset]::TryParse($capturedAt, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::RoundtripKind, [ref]$parsedTimestamp)
    }
    if (-not $isValidTimestamp) { $errors.Add('capturedAtUtc must be an ISO 8601 date-time string.') }

    $limitationsValue = Get-AndroidDesktopLiteReportProperty $Report 'limitations'
    $limitations = @()
    if (-not (Test-AndroidDesktopLiteReportArray $limitationsValue)) {
        $errors.Add('limitations must be an array of non-empty strings.')
    }
    else {
        foreach ($item in $limitationsValue) {
            if ($item -isnot [string] -or [string]::IsNullOrWhiteSpace($item)) { $errors.Add('Each limitation must be a non-empty string.') }
            else { $limitations += [string]$item }
        }
    }

    $reportHost = Get-AndroidDesktopLiteReportProperty $Report 'host'
    if (-not (Test-AndroidDesktopLiteReportObject $reportHost)) {
        $errors.Add('host must be a JSON object.')
        return [pscustomobject]@{ isValid = ($errors.Count -eq 0); errors = @($errors.ToArray()) }
    }

    $hostRequired = @('operatingSystem', 'windowsBuild', 'osArchitecture', 'cpu', 'physicalMemoryBytes', 'virtualization', 'gpuAdapters', 'androidTools')
    foreach ($name in $hostRequired) {
        if (-not (Test-AndroidDesktopLiteReportHasProperty $reportHost $name)) { $errors.Add("Missing required property 'host.$name'.") }
    }
    $hostAllowed = $hostRequired + @('systemVolumeFreeBytes')
    foreach ($name in (Get-AndroidDesktopLiteReportPropertyNames $reportHost)) {
        if ($name -notin $hostAllowed) { $errors.Add("Unexpected property 'host.$name'.") }
    }
    foreach ($name in @('operatingSystem', 'osArchitecture')) {
        $value = Get-AndroidDesktopLiteReportProperty $reportHost $name
        if ($value -isnot [string] -or [string]::IsNullOrWhiteSpace($value)) { $errors.Add("host.$name must be a non-empty string.") }
    }
    if (-not (Test-AndroidDesktopLiteReportInteger (Get-AndroidDesktopLiteReportProperty $reportHost 'windowsBuild') 0)) { $errors.Add('host.windowsBuild must be a non-negative integer.') }

    $cpu = Get-AndroidDesktopLiteReportProperty $reportHost 'cpu'
    if (-not (Test-AndroidDesktopLiteReportObject $cpu)) { $errors.Add('host.cpu must be a JSON object.') }
    else {
        $cpuRequired = @('model', 'logicalProcessorCount')
        foreach ($name in $cpuRequired) { if (-not (Test-AndroidDesktopLiteReportHasProperty $cpu $name)) { $errors.Add("Missing required property 'host.cpu.$name'.") } }
        foreach ($name in (Get-AndroidDesktopLiteReportPropertyNames $cpu)) { if ($name -notin $cpuRequired) { $errors.Add("Unexpected property 'host.cpu.$name'.") } }
        $model = Get-AndroidDesktopLiteReportProperty $cpu 'model'
        if ($null -eq $model) {
            if (-not (@($limitations | Where-Object { $_.StartsWith('host.cpu.model:', [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add('host.cpu.model is null without a matching limitation.') }
        }
        elseif ($model -isnot [string] -or [string]::IsNullOrWhiteSpace($model)) { $errors.Add('host.cpu.model must be a non-empty string or null.') }
        if (-not (Test-AndroidDesktopLiteReportInteger (Get-AndroidDesktopLiteReportProperty $cpu 'logicalProcessorCount') 1)) { $errors.Add('host.cpu.logicalProcessorCount must be a positive integer.') }
    }

    $memory = Get-AndroidDesktopLiteReportProperty $reportHost 'physicalMemoryBytes'
    if ($null -eq $memory) {
        if (-not (@($limitations | Where-Object { $_.StartsWith('host.physicalMemoryBytes:', [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add('host.physicalMemoryBytes is null without a matching limitation.') }
    }
    elseif (-not (Test-AndroidDesktopLiteReportInteger $memory 1)) { $errors.Add('host.physicalMemoryBytes must be a positive integer or null.') }

    if (Test-AndroidDesktopLiteReportHasProperty $reportHost 'systemVolumeFreeBytes') {
        $systemVolumeFree = Get-AndroidDesktopLiteReportProperty $reportHost 'systemVolumeFreeBytes'
        if ($null -eq $systemVolumeFree) {
            if (-not (@($limitations | Where-Object { $_.StartsWith('host.systemVolumeFreeBytes:', [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add('host.systemVolumeFreeBytes is null without a matching limitation.') }
        }
        elseif (-not (Test-AndroidDesktopLiteReportInteger $systemVolumeFree 0)) { $errors.Add('host.systemVolumeFreeBytes must be a non-negative integer or null.') }
    }

    $virtualization = Get-AndroidDesktopLiteReportProperty $reportHost 'virtualization'
    if (-not (Test-AndroidDesktopLiteReportObject $virtualization)) { $errors.Add('host.virtualization must be a JSON object.') }
    else {
        $virtRequired = @('firmwareEnabled', 'hypervisorPresent', 'windowsHypervisorPlatformState')
        foreach ($name in $virtRequired) { if (-not (Test-AndroidDesktopLiteReportHasProperty $virtualization $name)) { $errors.Add("Missing required property 'host.virtualization.$name'.") } }
        foreach ($name in (Get-AndroidDesktopLiteReportPropertyNames $virtualization)) { if ($name -notin $virtRequired) { $errors.Add("Unexpected property 'host.virtualization.$name'.") } }
        foreach ($name in @('firmwareEnabled', 'hypervisorPresent')) {
            $value = Get-AndroidDesktopLiteReportProperty $virtualization $name
            if ($null -eq $value) {
                if (-not (@($limitations | Where-Object { $_.StartsWith("host.virtualization.$name`:", [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add("host.virtualization.$name is null without a matching limitation.") }
            }
            elseif ($value -isnot [bool]) { $errors.Add("host.virtualization.$name must be a boolean or null.") }
        }
        $whpx = Get-AndroidDesktopLiteReportProperty $virtualization 'windowsHypervisorPlatformState'
        if ($null -eq $whpx) {
            if (-not (@($limitations | Where-Object { $_.StartsWith('host.virtualization.windowsHypervisorPlatformState:', [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add('host.virtualization.windowsHypervisorPlatformState is null without a matching limitation.') }
        }
        elseif ($whpx -isnot [string] -or [string]::IsNullOrWhiteSpace($whpx)) { $errors.Add('host.virtualization.windowsHypervisorPlatformState must be a non-empty string or null.') }
    }

    $gpuAdapters = Get-AndroidDesktopLiteReportProperty $reportHost 'gpuAdapters'
    if ($null -eq $gpuAdapters) {
        if (-not (@($limitations | Where-Object { $_.StartsWith('host.gpuAdapters:', [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add('host.gpuAdapters is null without a matching limitation.') }
    }
    elseif (-not (Test-AndroidDesktopLiteReportArray $gpuAdapters)) { $errors.Add('host.gpuAdapters must be an array or null.') }
    else {
        $index = 0
        foreach ($adapter in $gpuAdapters) {
            $path = "host.gpuAdapters[$index]"
            if (-not (Test-AndroidDesktopLiteReportObject $adapter)) { $errors.Add("$path must be a JSON object."); $index++; continue }
            $adapterRequired = @('name', 'driverVersion', 'adapterRamBytes')
            foreach ($name in $adapterRequired) { if (-not (Test-AndroidDesktopLiteReportHasProperty $adapter $name)) { $errors.Add("Missing required property '$path.$name'.") } }
            foreach ($name in (Get-AndroidDesktopLiteReportPropertyNames $adapter)) { if ($name -notin $adapterRequired) { $errors.Add("Unexpected property '$path.$name'.") } }
            $nameValue = Get-AndroidDesktopLiteReportProperty $adapter 'name'
            if ($null -eq $nameValue) {
                if (-not (@($limitations | Where-Object { $_.StartsWith("$path.name`:", [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add("$path.name is null without a matching limitation.") }
            }
            elseif ($nameValue -isnot [string] -or [string]::IsNullOrWhiteSpace($nameValue)) { $errors.Add("$path.name must be a non-empty string or null.") }
            $driver = Get-AndroidDesktopLiteReportProperty $adapter 'driverVersion'
            if ($null -eq $driver) {
                if (-not (@($limitations | Where-Object { $_.StartsWith("$path.driverVersion`:", [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add("$path.driverVersion is null without a matching limitation.") }
            }
            elseif ($driver -isnot [string] -or [string]::IsNullOrWhiteSpace($driver)) { $errors.Add("$path.driverVersion must be a non-empty string or null.") }
            $adapterRam = Get-AndroidDesktopLiteReportProperty $adapter 'adapterRamBytes'
            if ($null -eq $adapterRam) {
                if (-not (@($limitations | Where-Object { $_.StartsWith("$path.adapterRamBytes`:", [StringComparison]::Ordinal) }).Count -gt 0)) { $errors.Add("$path.adapterRamBytes is null without a matching limitation.") }
            }
            elseif (-not (Test-AndroidDesktopLiteReportInteger $adapterRam 0)) { $errors.Add("$path.adapterRamBytes must be a non-negative integer or null.") }
            $index++
        }
    }

    $androidTools = Get-AndroidDesktopLiteReportProperty $reportHost 'androidTools'
    if (-not (Test-AndroidDesktopLiteReportObject $androidTools)) { $errors.Add('host.androidTools must be a JSON object.') }
    else {
        $toolNames = @('adb', 'emulator', 'sdkmanager', 'avdmanager')
        foreach ($name in $toolNames) { if (-not (Test-AndroidDesktopLiteReportHasProperty $androidTools $name)) { $errors.Add("Missing required property 'host.androidTools.$name'.") } }
        foreach ($name in (Get-AndroidDesktopLiteReportPropertyNames $androidTools)) { if ($name -notin $toolNames) { $errors.Add("Unexpected property 'host.androidTools.$name'.") } }
        foreach ($name in $toolNames) {
            $pathValue = Get-AndroidDesktopLiteReportProperty $androidTools $name
            if ($null -ne $pathValue -and ($pathValue -isnot [string] -or [string]::IsNullOrWhiteSpace($pathValue))) { $errors.Add("host.androidTools.$name must be a non-empty executable path or null if not found on PATH.") }
        }
    }

    return [pscustomobject]@{
        isValid = ($errors.Count -eq 0)
        errors = @($errors.ToArray())
        schemaVersion = Get-AndroidDesktopLiteReportProperty $Report 'schemaVersion'
    }
}

Export-ModuleMember -Function Test-AndroidDesktopLiteHostCapabilities
