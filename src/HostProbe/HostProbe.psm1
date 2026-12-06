Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteSystemSnapshot {
    $limitations = [System.Collections.Generic.List[string]]::new()
    $cpuName = $null
    $firmwareVirtualization = $null
    $hypervisorPresent = $null
    $windowsHypervisorPlatform = $null
    $physicalMemoryBytes = $null
    $gpuAdapters = @()

    try {
        $cpuKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey(
            'HARDWARE\DESCRIPTION\System\CentralProcessor\0'
        )
        if ($null -ne $cpuKey) {
            $cpuName = [string]$cpuKey.GetValue('ProcessorNameString')
            $cpuKey.Dispose()
        }
    }
    catch {
        $limitations.Add('CPU model could not be read from the local registry.')
    }

    try {
        if (-not ('AndroidDesktopLite.NativeMemory' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace AndroidDesktopLite {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
    public class MemoryStatus {
        public uint Length = (uint)Marshal.SizeOf(typeof(MemoryStatus));
        public uint MemoryLoad;
        public ulong TotalPhysical;
        public ulong AvailablePhysical;
        public ulong TotalPageFile;
        public ulong AvailablePageFile;
        public ulong TotalVirtual;
        public ulong AvailableVirtual;
        public ulong AvailableExtendedVirtual;
    }
    public static class NativeMemory {
        [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
        public static extern bool GlobalMemoryStatusEx([In, Out] MemoryStatus status);
    }
}
'@ -ErrorAction Stop | Out-Null
        }
        $memoryStatus = [AndroidDesktopLite.MemoryStatus]::new()
        if ([AndroidDesktopLite.NativeMemory]::GlobalMemoryStatusEx($memoryStatus)) {
            $physicalMemoryBytes = [long]$memoryStatus.TotalPhysical
        }
        else {
            $limitations.Add('Physical memory capacity could not be read from Windows.')
        }
    }
    catch {
        $limitations.Add('Physical memory capacity could not be read from Windows.')
    }

    try {
        $processors = @(Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop)
        if ($processors.Count -gt 0) {
            $firmwareVirtualization = [bool]$processors[0].VirtualizationFirmwareEnabled
        }
    }
    catch {
        $limitations.Add('Firmware virtualization status is unavailable in this environment.')
    }

    try {
        $computer = Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop
        $hypervisorPresent = [bool]$computer.HypervisorPresent
    }
    catch {
        $limitations.Add('Hypervisor presence could not be queried through Windows management services.')
    }

    try {
        $featureCommand = Get-Command Get-WindowsOptionalFeature -ErrorAction SilentlyContinue
        if ($null -ne $featureCommand) {
            $feature = Get-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -ErrorAction Stop
            $windowsHypervisorPlatform = [string]$feature.State
        }
        else {
            $limitations.Add('Windows Hypervisor Platform state could not be queried: DISM PowerShell cmdlet is unavailable.')
        }
    }
    catch {
        $limitations.Add('Windows Hypervisor Platform state is unavailable; the query may require elevation.')
    }

    try {
        $videoControllers = @(Get-CimInstance -ClassName Win32_VideoController -ErrorAction Stop)
        $gpuAdapters = @($videoControllers | ForEach-Object {
            [ordered]@{
                name = [string]$_.Name
                driverVersion = [string]$_.DriverVersion
                adapterRamBytes = if ($null -ne $_.AdapterRAM) { [long]$_.AdapterRAM } else { $null }
            }
        })
    }
    catch {
        $limitations.Add('Graphics adapter details are unavailable through Windows management services.')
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
    param(
        [scriptblock]$SnapshotProvider
    )

    $snapshot = if ($null -ne $SnapshotProvider) {
        & $SnapshotProvider
    }
    else {
        Get-AndroidDesktopLiteSystemSnapshot
    }

    return [ordered]@{
        schemaVersion = 1
        capturedAtUtc = [DateTime]::UtcNow.ToString('o')
        host = [ordered]@{
            operatingSystem = $snapshot.operatingSystem
            windowsBuild = $snapshot.windowsBuild
            osArchitecture = $snapshot.osArchitecture
            cpu = [ordered]@{
                model = $snapshot.cpuName
                logicalProcessorCount = $snapshot.logicalProcessorCount
            }
            physicalMemoryBytes = $snapshot.physicalMemoryBytes
            virtualization = [ordered]@{
                firmwareEnabled = $snapshot.firmwareVirtualizationEnabled
                hypervisorPresent = $snapshot.hypervisorPresent
                windowsHypervisorPlatformState = $snapshot.windowsHypervisorPlatformState
            }
            gpuAdapters = @($snapshot.gpuAdapters)
            androidTools = $snapshot.androidTools
        }
        limitations = @($snapshot.limitations)
    }
}

Export-ModuleMember -Function Get-AndroidDesktopLiteHostCapabilities
