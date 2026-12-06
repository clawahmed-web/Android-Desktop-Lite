$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$probePath = Join-Path $root 'src\HostProbe\HostProbe.psm1'
$validatorPath = Join-Path $root 'src\HostProbe\HostCapabilitiesValidator.psm1'
$schemaPath = Join-Path $root 'docs\schemas\host-capabilities.schema.json'
Import-Module $probePath -Force
Import-Module $validatorPath -Force

function Assert-True {
    param([bool]$Value, [string]$Message)
    if (-not $Value) { throw $Message }
}

function Copy-Report {
    param([object]$Value)
    return ($Value | ConvertTo-Json -Depth 12 | ConvertFrom-Json)
}

function New-SampleSnapshot {
    return [ordered]@{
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
}

$schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json
$sample = New-SampleSnapshot
$complete = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $sample }
$completeResult = Test-AndroidDesktopLiteHostCapabilities -Report $complete -Schema $schema
Assert-True $completeResult.isValid ("Complete report should pass: " + ($completeResult.errors -join '; '))
Assert-True ($schema.properties.schemaVersion.const -eq 1) 'Schema must explicitly pin version 1.'
Assert-True ($schema.additionalProperties -eq $false) 'Top-level schema must reject extra properties.'
Assert-True (($schema.required -join ',') -eq 'schemaVersion,capturedAtUtc,host,limitations') 'Schema top-level required fields must match the report contract.'
Assert-True ($schema.properties.host.additionalProperties -eq $false) 'Host schema must reject extra properties.'
Assert-True (($schema.properties.host.required -join ',') -eq 'operatingSystem,windowsBuild,osArchitecture,cpu,physicalMemoryBytes,virtualization,gpuAdapters,androidTools') 'Schema must require every host report field.'

$partialSnapshot = [ordered]@{
    operatingSystem = 'Windows Test'
    windowsBuild = 26200
    osArchitecture = 'X64'
    cpuName = $null
    logicalProcessorCount = 8
    physicalMemoryBytes = $null
    firmwareVirtualizationEnabled = $null
    hypervisorPresent = $null
    windowsHypervisorPlatformState = $null
    gpuAdapters = $null
    androidTools = [ordered]@{ adb = $null; emulator = $null; sdkmanager = $null; avdmanager = $null }
    limitations = @()
}
$partial = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $partialSnapshot }
$partialResult = Test-AndroidDesktopLiteHostCapabilities -Report $partial -Schema $schema
Assert-True $partialResult.isValid ("Partial unknown report should pass with field limitations: " + ($partialResult.errors -join '; '))
Assert-True (@($partial.limitations | Where-Object { $_.StartsWith('host.cpu.model:', [StringComparison]::Ordinal) }).Count -eq 1) 'Unknown CPU model must have a matching limitation.'
Assert-True (@($partial.limitations | Where-Object { $_.StartsWith('host.gpuAdapters:', [StringComparison]::Ordinal) }).Count -eq 1) 'Unknown GPU list must have a matching limitation.'

$olderVersionReport = Copy-Report $complete
$olderVersionReport.host.PSObject.Properties.Remove('systemVolumeFreeBytes')
$olderVersionResult = Test-AndroidDesktopLiteHostCapabilities -Report $olderVersionReport -Schema $schema
Assert-True $olderVersionResult.isValid 'Older schemaVersion 1 reports without the optional disk measurement must remain valid.'

$missing = Copy-Report $complete
$missing.host.PSObject.Properties.Remove('windowsBuild')
$missingResult = Test-AndroidDesktopLiteHostCapabilities -Report $missing -Schema $schema
Assert-True (-not $missingResult.isValid) 'Missing required host fields must fail.'

$wrongType = Copy-Report $complete
$wrongType.host.cpu.logicalProcessorCount = '8'
$wrongTypeResult = Test-AndroidDesktopLiteHostCapabilities -Report $wrongType -Schema $schema
Assert-True (-not $wrongTypeResult.isValid) 'Wrong field types must fail.'

$unsupportedVersion = Copy-Report $complete
$unsupportedVersion.schemaVersion = 2
$versionResult = Test-AndroidDesktopLiteHostCapabilities -Report $unsupportedVersion -Schema $schema
Assert-True (-not $versionResult.isValid) 'Unsupported schema versions must fail.'

$stringVersion = Copy-Report $complete
$stringVersion.schemaVersion = '1'
$stringVersionResult = Test-AndroidDesktopLiteHostCapabilities -Report $stringVersion -Schema $schema
Assert-True (-not $stringVersionResult.isValid) 'Schema versions with the wrong JSON type must fail.'

$unknownWithoutReason = Copy-Report $partial
$unknownWithoutReason.limitations = @($unknownWithoutReason.limitations | Where-Object { -not $_.StartsWith('host.cpu.model:', [StringComparison]::Ordinal) })
$unknownResult = Test-AndroidDesktopLiteHostCapabilities -Report $unknownWithoutReason -Schema $schema
Assert-True (-not $unknownResult.isValid) 'Unknown values without matching limitations must fail.'

$badTimestamp = Copy-Report $complete
$badTimestamp.capturedAtUtc = 'not-a-date'
$timestampResult = Test-AndroidDesktopLiteHostCapabilities -Report $badTimestamp -Schema $schema
Assert-True (-not $timestampResult.isValid) 'Invalid timestamps must fail.'

$extraProperty = Copy-Report $complete
$extraProperty.host | Add-Member -NotePropertyName extraDiagnostic -NotePropertyValue 'unexpected'
$extraResult = Test-AndroidDesktopLiteHostCapabilities -Report $extraProperty -Schema $schema
Assert-True (-not $extraResult.isValid) 'Additional host properties must fail.'

$emptyGpuSnapshot = New-SampleSnapshot
$emptyGpuSnapshot.gpuAdapters = @()
$emptyGpu = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $emptyGpuSnapshot }
$emptyGpuResult = Test-AndroidDesktopLiteHostCapabilities -Report $emptyGpu -Schema $schema
Assert-True $emptyGpuResult.isValid ("Known empty GPU list should pass: " + ($emptyGpuResult.errors -join '; '))
Assert-True ($emptyGpu.host.gpuAdapters -is [System.Array] -and $emptyGpu.host.gpuAdapters.Count -eq 0) 'Known empty GPU list must remain an empty array.'
Assert-True (@($emptyGpu.limitations | Where-Object { $_.StartsWith('host.gpuAdapters:', [StringComparison]::Ordinal) }).Count -eq 0) 'Known empty GPU list must not be labeled unknown.'

$unknownGpuSnapshot = New-SampleSnapshot
$unknownGpuSnapshot.gpuAdapters = @([ordered]@{ name = $null; driverVersion = $null; adapterRamBytes = $null })
$unknownGpu = Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $unknownGpuSnapshot }
$unknownGpuResult = Test-AndroidDesktopLiteHostCapabilities -Report $unknownGpu -Schema $schema
Assert-True $unknownGpuResult.isValid ("Unknown GPU fields should pass with limitations: " + ($unknownGpuResult.errors -join '; '))
Assert-True (@($unknownGpu.limitations | Where-Object { $_.StartsWith('host.gpuAdapters[0].name:', [StringComparison]::Ordinal) }).Count -eq 1) 'Unknown adapter name needs its own limitation.'
$realReport = & (Join-Path $root 'tools\Get-HostCapabilities.ps1') | ConvertFrom-Json
$realResult = Test-AndroidDesktopLiteHostCapabilities -Report $realReport -Schema $schema
Assert-True $realResult.isValid ("Current host report should match versioned schema: " + ($realResult.errors -join '; '))

Write-Output 'PASS: complete and partial capability reports, unknown explanations, schema version, required fields, types, timestamps, and real host probe.'
