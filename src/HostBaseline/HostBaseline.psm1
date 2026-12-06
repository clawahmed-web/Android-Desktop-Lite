Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteBaselineValue {
    param([object]$InputObject, [string]$Name)
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return $InputObject[$Name] }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    return $property.Value
}

function New-AndroidDesktopLiteBaselineCheck {
    param([string]$Id, [string]$Status, [object]$Observed, [string]$Requirement)
    return [ordered]@{
        id = $Id
        status = $Status
        observed = $Observed
        requirement = $Requirement
    }
}

function Get-AndroidDesktopLiteCpuBaseline {
    param([AllowNull()][string]$Model)

    if ([string]::IsNullOrWhiteSpace($Model)) {
        return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'CPU model unavailable' }
    }

    $intel = [regex]::Match($Model, '(?i)\bIntel\b.*?\bCore(?:\(TM\))?\s+i[579]-?(\d{3,5})(?=\D|$)')
    if ($intel.Success) {
        $digits = $intel.Groups[1].Value
        $generation = if ($digits.Length -ge 5) { [int]$digits.Substring(0, 2) }
        elseif ($digits.Length -eq 4 -and [int]$digits.Substring(0, 2) -ge 10 -and [int]$digits.Substring(0, 2) -le 19) { [int]$digits.Substring(0, 2) }
        elseif ($digits.Length -eq 4) { [int]$digits.Substring(0, 1) }
        else { 1 }
        $status = if ($generation -ge 8) { 'PASS' } else { 'FAIL' }
        return [pscustomobject]@{
            status = $status
            observed = "Recognized Intel Core generation $generation"
        }
    }

    $amd = [regex]::Match($Model, '(?i)\bAMD\b.*?\bRyzen\s+[579]\s+(\d{4,5})(?=\D|$)')
    if ($amd.Success) {
        $generation = [int]$amd.Groups[1].Value.Substring(0, 1)
        $status = if ($generation -ge 1) { 'PASS' } else { 'FAIL' }
        return [pscustomobject]@{
            status = $status
            observed = "Recognized AMD Ryzen generation $generation"
        }
    }

    return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'CPU model not recognized by this reference check' }
}

function Get-AndroidDesktopLiteWindowsBaseline {
    param([string]$OperatingSystem, [long]$WindowsBuild)

    if ($OperatingSystem -notmatch '^(?i)(Microsoft\s+)?Windows(?:\s+NT)?(?=\s|$)') {
        if ($OperatingSystem -match '(?i)\b(Linux|Darwin|macOS|Mac OS)\b') {
            return [pscustomobject]@{ status = 'FAIL'; observed = 'Not Windows' }
        }
        return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Operating-system family unrecognized' }
    }
    if ($WindowsBuild -lt 10240) {
        if ($WindowsBuild -le 0) {
            return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Windows build unavailable' }
        }
        return [pscustomobject]@{ status = 'FAIL'; observed = "Windows build $WindowsBuild" }
    }
    return [pscustomobject]@{ status = 'PASS'; observed = "Windows build $WindowsBuild" }
}

function Get-AndroidDesktopLiteArchitectureBaseline {
    param([string]$Architecture)
    switch -Regex ($Architecture) {
        '^(?i:X64|AMD64|X86_64)$' { return [pscustomobject]@{ status = 'PASS'; observed = 'x64' } }
        '^(?i:X86|ARM|ARM64|ARM64EC)$' { return [pscustomobject]@{ status = 'FAIL'; observed = 'Not x64' } }
        default { return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Architecture unrecognized' } }
    }
}

function Get-AndroidDesktopLiteThresholdBaseline {
    param([object]$Value, [long]$MinimumBytes)
    if ($null -eq $Value) {
        return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Measurement unavailable' }
    }
    try {
        $bytes = [decimal]$Value
        if ($bytes -lt 0 -or $bytes -ne [decimal]::Truncate($bytes)) {
            return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Measurement invalid' }
        }
        $amount = [math]::Round([double]($bytes / 1000000000), 2)
        $status = if ($bytes -ge $MinimumBytes) { 'PASS' } else { 'FAIL' }
        return [pscustomobject]@{ status = $status; observed = "$amount GB" }
    }
    catch {
        return [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Measurement invalid' }
    }
}

function Get-AndroidDesktopLiteHostBaselineCheck {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Report)

    $validatorPath = Join-Path $PSScriptRoot '..\HostProbe\HostCapabilitiesValidator.psm1'
    $schemaPath = Join-Path $PSScriptRoot '..\..\docs\schemas\host-capabilities.schema.json'
    Import-Module $validatorPath -Force
    $schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json
    $validation = Test-AndroidDesktopLiteHostCapabilities -Report $Report -Schema $schema
    if (-not $validation.isValid) {
        throw ('The host capability report is invalid: ' + ($validation.errors -join '; '))
    }

    $reportHost = Get-AndroidDesktopLiteBaselineValue $Report 'host'
    $cpu = Get-AndroidDesktopLiteBaselineValue $reportHost 'cpu'
    $virtualization = Get-AndroidDesktopLiteBaselineValue $reportHost 'virtualization'
    $operatingSystem = [string](Get-AndroidDesktopLiteBaselineValue $reportHost 'operatingSystem')
    $windowsBuild = [long](Get-AndroidDesktopLiteBaselineValue $reportHost 'windowsBuild')
    $architecture = [string](Get-AndroidDesktopLiteBaselineValue $reportHost 'osArchitecture')
    $cpuCheck = Get-AndroidDesktopLiteCpuBaseline ([string](Get-AndroidDesktopLiteBaselineValue $cpu 'model'))
    $windowsCheck = Get-AndroidDesktopLiteWindowsBaseline $operatingSystem $windowsBuild
    $architectureCheck = Get-AndroidDesktopLiteArchitectureBaseline $architecture
    $memoryCheck = Get-AndroidDesktopLiteThresholdBaseline (Get-AndroidDesktopLiteBaselineValue $reportHost 'physicalMemoryBytes') 16000000000
    $diskValue = $null
    if ($null -ne $reportHost -and $reportHost -is [System.Collections.IDictionary] -and $reportHost.Contains('systemVolumeFreeBytes')) {
        $diskValue = $reportHost['systemVolumeFreeBytes']
    }
    elseif ($null -ne $reportHost -and $null -ne $reportHost.PSObject.Properties['systemVolumeFreeBytes']) {
        $diskValue = $reportHost.systemVolumeFreeBytes
    }
    $diskCheck = Get-AndroidDesktopLiteThresholdBaseline $diskValue 16000000000
    $firmwareEnabled = Get-AndroidDesktopLiteBaselineValue $virtualization 'firmwareEnabled'
    if ($firmwareEnabled -is [bool]) {
        $virtualizationCheck = if ($firmwareEnabled) {
            [pscustomobject]@{ status = 'PASS'; observed = 'Enabled' }
        } else {
            [pscustomobject]@{ status = 'FAIL'; observed = 'Disabled' }
        }
    }
    else {
        $virtualizationCheck = [pscustomobject]@{ status = 'UNKNOWN'; observed = 'Firmware virtualization state unavailable' }
    }

    $checks = @(
        (New-AndroidDesktopLiteBaselineCheck 'windowsVersion' $windowsCheck.status $windowsCheck.observed '64-bit Windows 10 or newer'),
        (New-AndroidDesktopLiteBaselineCheck 'osArchitecture' $architectureCheck.status $architectureCheck.observed 'x64 operating system'),
        (New-AndroidDesktopLiteBaselineCheck 'cpu' $cpuCheck.status $cpuCheck.observed 'Intel Core i5/i7/i9 generation 8+ or AMD Ryzen generation 1+'),
        (New-AndroidDesktopLiteBaselineCheck 'virtualization' $virtualizationCheck.status $virtualizationCheck.observed 'Hardware virtualization enabled in firmware'),
        (New-AndroidDesktopLiteBaselineCheck 'physicalMemory' $memoryCheck.status $memoryCheck.observed 'At least 16 GB physical memory'),
        (New-AndroidDesktopLiteBaselineCheck 'systemVolumeFreeSpace' $diskCheck.status $diskCheck.observed 'At least 16 GB free on the Windows system volume')
    )
    $statuses = @($checks | ForEach-Object { $_.status })
    $overall = if ($statuses -contains 'FAIL') { 'FAIL' }
    elseif ($statuses -contains 'UNKNOWN') { 'UNKNOWN' }
    else { 'PASS' }

    return [ordered]@{
        profileVersion = 1
        profileId = 'android-emulator-windows-minimum'
        sourceSchemaVersion = 1
        createdAtUtc = [DateTime]::UtcNow.ToString('o')
        overallStatus = $overall
        referenceUrls = @(
            'https://developer.android.com/studio/install#system-requirements',
            'https://developer.android.com/studio/run/emulator'
        )
        checks = $checks
    }
}

Export-ModuleMember -Function Get-AndroidDesktopLiteHostBaselineCheck
