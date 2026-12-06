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

Write-Output 'PASS: host probe serialization, field mapping, and unavailable-value handling.'
