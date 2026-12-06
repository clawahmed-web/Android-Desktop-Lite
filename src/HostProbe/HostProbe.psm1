Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteSnapshotValue {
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

function Get-AndroidDesktopLiteSystemSnapshot {
    $limitations = [System.Collections.Generic.List[string]]::new()
    $cpuName = $null
    $firmwareVirtualization = $null
    $hypervisorPresent = $null
    $windowsHypervisorPlatform = $null
    $physicalMemoryBytes = $null
    $systemVolumeFreeBytes = $null
    $gpuAdapters = $null

    try {
        $cpuKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('HARDWARE\DESCRIPTION\System\CentralProcessor\0')
        if ($null -ne $cpuKey) {
            $cpuName = [string]$cpuKey.GetValue('ProcessorNameString')
            $cpuKey.Dispose()
        }
        if ([string]::IsNullOrWhiteSpace($cpuName)) {
            $limitations.Add('host.cpu.model: CPU model was not returned by the local registry.')
        }
    }
    catch {
        $limitations.Add('host.cpu.model: CPU model could not be read from the local registry.')
    }

    try {
        if (-not ('AndroidDesktopLite.NativeMemory' -as [type])) {
            $nativeSource = 'using System; using System.Runtime.InteropServices; namespace AndroidDesktopLite { [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)] public class MemoryStatus { public uint Length = (uint)Marshal.SizeOf(typeof(MemoryStatus)); public uint MemoryLoad; public ulong TotalPhysical; public ulong AvailablePhysical; public ulong TotalPageFile; public ulong AvailablePageFile; public ulong TotalVirtual; public ulong AvailableVirtual; public ulong AvailableExtendedVirtual; } public static class NativeMemory { [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)] public static extern bool GlobalMemoryStatusEx([In, Out] MemoryStatus status); } }'
            Add-Type -TypeDefinition $nativeSource -ErrorAction Stop | Out-Null
        }
        $memoryStatus = [AndroidDesktopLite.MemoryStatus]::new()
        if ([AndroidDesktopLite.NativeMemory]::GlobalMemoryStatusEx($memoryStatus)) {
            $physicalMemoryBytes = [long]$memoryStatus.TotalPhysical
        }
        else {
            $limitations.Add('host.physicalMemoryBytes: Windows did not return physical memory capacity.')
        }
    }
    catch {
        $limitations.Add('host.physicalMemoryBytes: physical memory capacity could not be read from Windows.')
    }

    try {
        $systemRoot = [System.IO.Path]::GetPathRoot([Environment]::SystemDirectory)
        if ([string]::IsNullOrWhiteSpace($systemRoot)) { throw 'System volume is unavailable.' }
        $systemDrive = [System.IO.DriveInfo]::new($systemRoot)
        if ($systemDrive.IsReady) {
            $systemVolumeFreeBytes = [long]$systemDrive.AvailableFreeSpace
        }
        else {
            $limitations.Add('host.systemVolumeFreeBytes: Windows system volume is not ready.')
        }
    }
    catch {
        $limitations.Add('host.systemVolumeFreeBytes: free space on the Windows system volume is unavailable.')
    }

    try {
        $processors = @(Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop)
        if ($processors.Count -gt 0 -and $null -ne $processors[0].VirtualizationFirmwareEnabled) {
            $firmwareVirtualization = [bool]$processors[0].VirtualizationFirmwareEnabled
        }
        else {
            $limitations.Add('host.virtualization.firmwareEnabled: Windows returned no virtualization value.')
        }
    }
    catch {
        $limitations.Add('host.virtualization.firmwareEnabled: firmware virtualization status is unavailable in this environment.')
    }

    try {
        $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
        if ($null -ne $computer.HypervisorPresent) {
            $hypervisorPresent = [bool]$computer.HypervisorPresent
        }
        else {
            $limitations.Add('host.virtualization.hypervisorPresent: Windows returned no hypervisor value.')
        }
    }
    catch {
        $limitations.Add('host.virtualization.hypervisorPresent: hypervisor presence could not be queried through Windows management services.')
    }

    try {
        $featureCommand = Get-Command Get-WindowsOptionalFeature -ErrorAction SilentlyContinue
        if ($null -ne $featureCommand) {
            $feature = Get-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -ErrorAction Stop
            if ($null -ne $feature.State -and -not [string]::IsNullOrWhiteSpace([string]$feature.State)) {
                $windowsHypervisorPlatform = [string]$feature.State
            }
            else {
                $limitations.Add('host.virtualization.windowsHypervisorPlatformState: Windows returned no feature state.')
            }
        }
        else {
            $limitations.Add('host.virtualization.windowsHypervisorPlatformState: DISM PowerShell cmdlet is unavailable.')
        }
    }
    catch {
        $limitations.Add('host.virtualization.windowsHypervisorPlatformState: state is unavailable; the query may require elevation.')
    }

    try {
        $videoControllers = @(Get-CimInstance -ClassName Win32_VideoController -ErrorAction Stop)
        $gpuAdapters = @()
        $adapterIndex = 0
        foreach ($videoController in $videoControllers) {
            $adapterName = if ([string]::IsNullOrWhiteSpace([string]$videoController.Name)) { $null } else { [string]$videoController.Name }
            $driverVersion = if ([string]::IsNullOrWhiteSpace([string]$videoController.DriverVersion)) { $null } else { [string]$videoController.DriverVersion }
            $adapterRamBytes = if ($null -ne $videoController.AdapterRAM) { [long]$videoController.AdapterRAM } else { $null }
            if ($null -eq $adapterName) { $limitations.Add("host.gpuAdapters[$adapterIndex].name: adapter name is unavailable.") }
            if ($null -eq $driverVersion) { $limitations.Add("host.gpuAdapters[$adapterIndex].driverVersion: driver version is unavailable.") }
            if ($null -eq $adapterRamBytes) { $limitations.Add("host.gpuAdapters[$adapterIndex].adapterRamBytes: adapter memory is unavailable.") }
            $gpuAdapters += [ordered]@{
                name = $adapterName
                driverVersion = $driverVersion
                adapterRamBytes = $adapterRamBytes
            }
            $adapterIndex++
        }
    }
    catch {
        $gpuAdapters = $null
        $limitations.Add('host.gpuAdapters: graphics adapter details are unavailable through Windows management services.')
    }

    $androidTools = [ordered]@{}
    foreach ($toolName in @('adb', 'emulator', 'sdkmanager', 'avdmanager')) {
        $tool = Get-Command $toolName -ErrorAction SilentlyContinue
        $androidTools[$toolName] = if ($null -ne $tool) { [string]$tool.Source } else { $null }
    }

    return [ordered]@{
        operatingSystem = [Environment]::OSVersion.VersionString
        windowsBuild = [Environment]::OSVersion.Version.Build
        osArchitecture = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
        cpuName = $cpuName
        logicalProcessorCount = [Environment]::ProcessorCount
        physicalMemoryBytes = $physicalMemoryBytes
        firmwareVirtualizationEnabled = $firmwareVirtualization
        hypervisorPresent = $hypervisorPresent
        windowsHypervisorPlatformState = $windowsHypervisorPlatform
        gpuAdapters = $gpuAdapters
        androidTools = $androidTools
        limitations = @($limitations.ToArray())
    }
}

function Get-AndroidDesktopLiteHostCapabilities {
    [CmdletBinding()]
    param([scriptblock]$SnapshotProvider)

    $snapshot = if ($null -ne $SnapshotProvider) { & $SnapshotProvider } else { Get-AndroidDesktopLiteSystemSnapshot }
    $limitations = [System.Collections.Generic.List[string]]::new()
    foreach ($limitation in @(Get-AndroidDesktopLiteSnapshotValue $snapshot 'limitations')) {
        if (-not [string]::IsNullOrWhiteSpace([string]$limitation)) { $limitations.Add([string]$limitation) }
    }

    $unknownValues = @(
        [pscustomobject]@{ path = 'host.cpu.model'; value = Get-AndroidDesktopLiteSnapshotValue $snapshot 'cpuName' },
        [pscustomobject]@{ path = 'host.physicalMemoryBytes'; value = Get-AndroidDesktopLiteSnapshotValue $snapshot 'physicalMemoryBytes' },
        [pscustomobject]@{ path = 'host.systemVolumeFreeBytes'; value = Get-AndroidDesktopLiteSnapshotValue $snapshot 'systemVolumeFreeBytes' },
        [pscustomobject]@{ path = 'host.virtualization.firmwareEnabled'; value = Get-AndroidDesktopLiteSnapshotValue $snapshot 'firmwareVirtualizationEnabled' },
        [pscustomobject]@{ path = 'host.virtualization.hypervisorPresent'; value = Get-AndroidDesktopLiteSnapshotValue $snapshot 'hypervisorPresent' },
        [pscustomobject]@{ path = 'host.virtualization.windowsHypervisorPlatformState'; value = Get-AndroidDesktopLiteSnapshotValue $snapshot 'windowsHypervisorPlatformState' }
    )
    foreach ($unknown in $unknownValues) {
        if ($null -eq $unknown.value -or ($unknown.value -is [string] -and [string]::IsNullOrWhiteSpace($unknown.value))) {
            $hasFieldLimitation = $false
            foreach ($limitation in $limitations) {
                if ($limitation.StartsWith($unknown.path + ':', [StringComparison]::Ordinal)) { $hasFieldLimitation = $true; break }
            }
            if (-not $hasFieldLimitation) { $limitations.Add($unknown.path + ': value is unknown in this environment.') }
        }
    }
    $gpuSnapshot = $null
    if ($snapshot -is [System.Collections.IDictionary]) {
        if ($snapshot.Contains('gpuAdapters')) { $gpuSnapshot = $snapshot['gpuAdapters'] }
    }
    else {
        $gpuSnapshot = Get-AndroidDesktopLiteSnapshotValue $snapshot 'gpuAdapters'
    }
    if ($gpuSnapshot -isnot [System.Array] -and $gpuSnapshot -isnot [System.Collections.IDictionary]) {
        $hasGpuLimitation = $false
        foreach ($limitation in $limitations) {
            if ($limitation.StartsWith('host.gpuAdapters:', [StringComparison]::Ordinal)) { $hasGpuLimitation = $true; break }
        }
        if (-not $hasGpuLimitation) { $limitations.Add('host.gpuAdapters: value is unknown in this environment.') }
    }
    [object[]]$normalizedGpuAdapters = $null
    $gpuAdapterValues = [System.Collections.Generic.List[object]]::new()
    if ($null -ne $gpuSnapshot) {
        if ($gpuSnapshot -is [System.Collections.IDictionary]) {
            $gpuAdapterValues.Add($gpuSnapshot)
        }
        else {
            foreach ($adapter in $gpuSnapshot) { $gpuAdapterValues.Add($adapter) }
        }
        $gpuIndex = 0
        foreach ($adapter in $gpuAdapterValues) {
            foreach ($field in @('name', 'driverVersion', 'adapterRamBytes')) {
                if ($null -eq (Get-AndroidDesktopLiteSnapshotValue $adapter $field)) {
                    $fieldPath = "host.gpuAdapters[$gpuIndex].$field"
                    $hasFieldLimitation = $false
                    foreach ($limitation in $limitations) {
                        if ($limitation.StartsWith($fieldPath + ':', [StringComparison]::Ordinal)) { $hasFieldLimitation = $true; break }
                    }
                    if (-not $hasFieldLimitation) { $limitations.Add($fieldPath + ': value is unknown in this environment.') }
                }
            }
            $gpuIndex++
        }
    }
    if ($gpuSnapshot -is [System.Array] -or $gpuSnapshot -is [System.Collections.IDictionary]) { [object[]]$normalizedGpuAdapters = $gpuAdapterValues.ToArray() }

    return [ordered]@{
        schemaVersion = 1
        capturedAtUtc = [DateTime]::UtcNow.ToString('o')
        host = [ordered]@{
            operatingSystem = Get-AndroidDesktopLiteSnapshotValue $snapshot 'operatingSystem'
            windowsBuild = Get-AndroidDesktopLiteSnapshotValue $snapshot 'windowsBuild'
            osArchitecture = Get-AndroidDesktopLiteSnapshotValue $snapshot 'osArchitecture'
            cpu = [ordered]@{
                model = if ([string]::IsNullOrWhiteSpace([string](Get-AndroidDesktopLiteSnapshotValue $snapshot 'cpuName'))) { $null } else { [string](Get-AndroidDesktopLiteSnapshotValue $snapshot 'cpuName') }
                logicalProcessorCount = Get-AndroidDesktopLiteSnapshotValue $snapshot 'logicalProcessorCount'
            }
            physicalMemoryBytes = Get-AndroidDesktopLiteSnapshotValue $snapshot 'physicalMemoryBytes'
            systemVolumeFreeBytes = Get-AndroidDesktopLiteSnapshotValue $snapshot 'systemVolumeFreeBytes'
            virtualization = [ordered]@{
                firmwareEnabled = Get-AndroidDesktopLiteSnapshotValue $snapshot 'firmwareVirtualizationEnabled'
                hypervisorPresent = Get-AndroidDesktopLiteSnapshotValue $snapshot 'hypervisorPresent'
                windowsHypervisorPlatformState = Get-AndroidDesktopLiteSnapshotValue $snapshot 'windowsHypervisorPlatformState'
            }
            gpuAdapters = $normalizedGpuAdapters
            androidTools = Get-AndroidDesktopLiteSnapshotValue $snapshot 'androidTools'
        }
        limitations = @($limitations.ToArray())
    }
}

Export-ModuleMember -Function Get-AndroidDesktopLiteHostCapabilities
