$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\HostProbe\HostProbe.psm1'
Import-Module $modulePath -Force

function Assert-Equal {
    param(
        [object]$Actual,
        [object]$Expected,
        [string]$Message
    )

    if ($Actual -ne $Expected) {
        throw "$Message Expected '$Expected'; got '$Actual'."
    }
}

$sample = [ordered]@{
    operatingSystem = 'Windows Test'
    windowsBuild = 26200
    osArchitecture = 'X64'
    cpuName = 'Test CPU'
    logicalProcessorCount = 8
    physicalMemoryBytes = 17179869184
    systemVolumeFreeBytes = 34359738368
    firmwareVirtualizationEnabled = $true
    hypervisorPresent = $false
    windowsHypervisorPlatformState = 'Enabled'
    gpuAdapters = @([ordered]@{ name = 'Test GPU'; driverVersion = '1.2.3'; adapterRamBytes = 1073741824 })
    androidTools = [ordered]@{ adb = 'C:\sdk\platform-tools\adb.exe'; emulator = $null; sdkmanager = $null; avdmanager = $null }
    limitations = @()
}

$result = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $sample }
Assert-Equal $result.schemaVersion 1 'Schema version is incorrect.'
Assert-Equal $result.host.operatingSystem 'Windows Test' 'Operating system was not preserved.'
Assert-Equal $result.host.windowsBuild 26200 'Windows build was not preserved.'
Assert-Equal $result.host.osArchitecture 'X64' 'OS architecture was not preserved.'
Assert-Equal $result.host.virtualization.hypervisorPresent $false 'Hypervisor presence was not preserved.'
Assert-Equal $result.host.cpu.model 'Test CPU' 'CPU model was not preserved.'
Assert-Equal $result.host.cpu.logicalProcessorCount 8 'Processor count was not preserved.'
Assert-Equal $result.host.physicalMemoryBytes 17179869184 'Memory size was not preserved.'
Assert-Equal $result.host.systemVolumeFreeBytes 34359738368 'System volume free space was not preserved.'
Assert-Equal $result.host.virtualization.firmwareEnabled $true 'Firmware virtualization was not preserved.'
Assert-Equal $result.host.virtualization.windowsHypervisorPlatformState 'Enabled' 'WHPX state was not preserved.'
Assert-Equal (@($result.limitations | Where-Object { $_ -like 'host.virtualization.*' }).Count) 0 'Known virtualization states must not be marked unavailable.'
Assert-Equal $result.host.gpuAdapters.Count 1 'GPU adapter list was not preserved.'
Assert-Equal $result.host.androidTools.adb 'C:\sdk\platform-tools\adb.exe' 'Android tooling path was not preserved.'

$json = $result | ConvertTo-Json -Depth 8
$roundTrip = $json | ConvertFrom-Json
Assert-Equal $roundTrip.schemaVersion 1 'Capability report did not round-trip through JSON.'

$unavailable = [ordered]@{
    operatingSystem = 'Windows Test'
    windowsBuild = 26200
    osArchitecture = 'X64'
    cpuName = $null
    logicalProcessorCount = 8
    physicalMemoryBytes = $null
    firmwareVirtualizationEnabled = $null
    hypervisorPresent = $null
    windowsHypervisorPlatformState = $null
    firmwareVirtualizationReasonCode = 'ACCESS_DENIED'
    hypervisorPresentReasonCode = 'QUERY_FAILED'
    windowsHypervisorPlatformReasonCode = 'UNSUPPORTED'
    gpuAdapters = @()
    androidTools = [ordered]@{ adb = $null; emulator = $null; sdkmanager = $null; avdmanager = $null }
    limitations = @('A privileged query was unavailable.')
}

$unavailableResult = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $unavailable }
Assert-Equal $unavailableResult.host.physicalMemoryBytes $null 'Unavailable memory must remain unknown.'
Assert-Equal $unavailableResult.host.virtualization.firmwareEnabled $null 'Unavailable virtualization must remain unknown.'
Assert-Equal (@($unavailableResult.limitations | Where-Object { $_.StartsWith('host.cpu.model:', [StringComparison]::Ordinal) }).Count) 1 'Unknown CPU must have a matching limitation.'
Assert-Equal (@($unavailableResult.limitations | Where-Object { $_.StartsWith('host.physicalMemoryBytes:', [StringComparison]::Ordinal) }).Count) 1 'Unknown memory must have a matching limitation.'
Assert-Equal (@($unavailableResult.limitations | Where-Object { $_.StartsWith('host.virtualization.firmwareEnabled:', [StringComparison]::Ordinal) }).Count) 1 'Unknown virtualization must have a matching limitation.'
Assert-Equal (@($unavailableResult.limitations | Where-Object { $_ -eq 'host.virtualization.firmwareEnabled: ACCESS_DENIED' }).Count) 1 'Permission failures must retain a stable reason code.'
Assert-Equal (@($unavailableResult.limitations | Where-Object { $_ -eq 'host.virtualization.hypervisorPresent: QUERY_FAILED' }).Count) 1 'Management query failures must retain a stable reason code.'
Assert-Equal (@($unavailableResult.limitations | Where-Object { $_ -eq 'host.virtualization.windowsHypervisorPlatformState: UNSUPPORTED' }).Count) 1 'Missing feature-query support must retain a stable reason code.'

$deniedError = [System.Management.Automation.ErrorRecord]::new([System.UnauthorizedAccessException]::new('private path and error text'), 'Denied', [System.Management.Automation.ErrorCategory]::PermissionDenied, $null)
$failedError = [System.Management.Automation.ErrorRecord]::new([System.InvalidOperationException]::new('private provider details'), 'ProviderFailure', [System.Management.Automation.ErrorCategory]::NotSpecified, $null)
Assert-Equal (Get-AndroidDesktopLiteQueryFailureCode $deniedError) 'ACCESS_DENIED' 'Permission failures must map to a stable code.'
Assert-Equal (Get-AndroidDesktopLiteQueryFailureCode $failedError) 'QUERY_FAILED' 'Other management failures must map to a stable code.'
$classifiedSnapshot = [ordered]@{}
foreach ($key in $unavailable.Keys) { $classifiedSnapshot[$key] = $unavailable[$key] }
$classifiedSnapshot.limitations = @()
$classifiedSnapshot.firmwareVirtualizationReasonCode = Get-AndroidDesktopLiteQueryFailureCode $deniedError
$classifiedSnapshot.hypervisorPresentReasonCode = Get-AndroidDesktopLiteQueryFailureCode $failedError
$classifiedResult = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $classifiedSnapshot }
$classifiedJson = $classifiedResult | ConvertTo-Json -Depth 8 -Compress
Assert-Equal (@($classifiedResult.limitations | Where-Object { $_ -eq 'host.virtualization.firmwareEnabled: ACCESS_DENIED' }).Count) 1 'Denied queries must retain only the stable access code.'
Assert-Equal (@($classifiedResult.limitations | Where-Object { $_ -eq 'host.virtualization.hypervisorPresent: QUERY_FAILED' }).Count) 1 'Failed queries must retain only the stable query code.'
Assert-Equal ([bool]$classifiedJson.Contains('private path and error text')) $false 'Raw permission error text must not enter the report.'
Assert-Equal ([bool]$classifiedJson.Contains('private provider details')) $false 'Raw provider error text must not enter the report.'
Import-Module (Join-Path $PSScriptRoot '..\src\SafeDiagnostics\SafeDiagnosticReport.psm1') -Force
$safeClassified = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $classifiedResult
$safeClassifiedJson = $safeClassified | ConvertTo-Json -Depth 10 -Compress
Assert-Equal ([bool]$safeClassifiedJson.Contains('ACCESS_DENIED')) $false 'Safe diagnostics must not export virtualization query details.'
Assert-Equal ([bool]$safeClassifiedJson.Contains('QUERY_FAILED')) $false 'Safe diagnostics must not export management error codes.'

$disabled = [ordered]@{
    operatingSystem = 'Windows Test'
    windowsBuild = 19045
    osArchitecture = 'X64'
    cpuName = 'Test CPU'
    logicalProcessorCount = 8
    physicalMemoryBytes = 17179869184
    systemVolumeFreeBytes = 34359738368
    firmwareVirtualizationEnabled = $false
    hypervisorPresent = $false
    windowsHypervisorPlatformState = 'Disabled'
    gpuAdapters = @()
    androidTools = [ordered]@{ adb = $null; emulator = $null; sdkmanager = $null; avdmanager = $null }
    limitations = @()
}
$disabledResult = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $disabled }
Assert-Equal $disabledResult.host.virtualization.firmwareEnabled $false 'Known disabled firmware virtualization must remain false.'
Assert-Equal $disabledResult.host.virtualization.hypervisorPresent $false 'Known absent hypervisor must remain false.'
Assert-Equal $disabledResult.host.virtualization.windowsHypervisorPlatformState 'Disabled' 'Known disabled WHPX must remain distinct from unknown.'
Assert-Equal (@($disabledResult.limitations | Where-Object { $_ -like 'host.virtualization.*' }).Count) 0 'Known disabled virtualization states must not be labeled unknown.'

Write-Output 'PASS: host probe serialization, field mapping, and unavailable-value handling.'
