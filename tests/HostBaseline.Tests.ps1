$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$probePath = Join-Path $root 'src\HostProbe\HostProbe.psm1'
$baselinePath = Join-Path $root 'src\HostBaseline\HostBaseline.psm1'
$schemaPath = Join-Path $root 'docs\schemas\host-baseline-report.schema.json'
Import-Module $probePath -Force
Import-Module $baselinePath -Force

function Assert-True {
    param([bool]$Value, [string]$Message)
    if (-not $Value) { throw $Message }
}

function Copy-Report {
    param([object]$Value)
    return ($Value | ConvertTo-Json -Depth 12 | ConvertFrom-Json)
}

function New-Snapshot {
    param(
        [string]$OperatingSystem = 'Microsoft Windows NT 10.0.19045.0',
        [long]$WindowsBuild = 19045,
        [string]$Architecture = 'X64',
        [AllowNull()][string]$CpuName = 'Intel(R) Core(TM) i5-8250U CPU @ 1.60GHz',
        [AllowNull()][object]$MemoryBytes = 16000000000,
        [AllowNull()][object]$DiskFreeBytes = 16000000000,
        [AllowNull()][object]$FirmwareVirtualization = $true
    )
    return [ordered]@{
        operatingSystem = $OperatingSystem
        windowsBuild = $WindowsBuild
        osArchitecture = $Architecture
        cpuName = $CpuName
        logicalProcessorCount = 8
        physicalMemoryBytes = $MemoryBytes
        systemVolumeFreeBytes = $DiskFreeBytes
        firmwareVirtualizationEnabled = $FirmwareVirtualization
        hypervisorPresent = $false
        windowsHypervisorPlatformState = 'Disabled'
        gpuAdapters = @()
        androidTools = [ordered]@{ adb = $null; emulator = $null; sdkmanager = $null; avdmanager = $null }
        limitations = @()
    }
}

function New-Report {
    param([object]$Snapshot)
    return Get-AndroidDesktopLiteHostCapabilities -SnapshotProvider { $Snapshot }
}

function Assert-Status {
    param([object]$Check, [string]$Id, [string]$Expected)
    $match = @($Check.checks | Where-Object { $_.id -eq $Id })
    Assert-True ($match.Count -eq 1) "Expected exactly one $Id check."
    Assert-True ($match[0].status -eq $Expected) "$Id should be $Expected, got $($match[0].status)."
}

$outputSchema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json
$complete = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report (New-Snapshot))
Assert-True ($complete.profileVersion -eq 1) 'Baseline profile version must be 1.'
Assert-True ($complete.profileId -eq 'android-emulator-windows-minimum') 'Baseline profile identifier is incorrect.'
Assert-True ($complete.overallStatus -eq 'PASS') 'A complete in-range fixture should pass.'
Assert-True ($complete.checks.Count -eq 6) 'Exactly six documented checks are required.'
Assert-True ((@($complete.Keys | Sort-Object) -join ',') -eq (@('checks','createdAtUtc','overallStatus','profileId','profileVersion','referenceUrls','sourceSchemaVersion' | Sort-Object) -join ',')) 'Baseline top-level result shape must stay exact.'
foreach ($check in $complete.checks) {
    Assert-True ((@($check.Keys | Sort-Object) -join ',') -eq (@('id','observed','requirement','status' | Sort-Object) -join ',')) 'Each result row must use the strict documented shape.'
}
foreach ($check in $complete.checks) { Assert-Status $complete $check.id 'PASS' }
Assert-True ($outputSchema.properties.overallStatus.enum -contains $complete.overallStatus) 'Output status must match the output schema.'

$failureSnapshot = New-Snapshot -OperatingSystem 'Microsoft Windows NT 6.3.9600.0' -WindowsBuild 9600 -Architecture 'X86' -CpuName 'Intel Core i5-7500' -MemoryBytes 8589934592 -DiskFreeBytes 8589934592 -FirmwareVirtualization $false
$failure = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $failureSnapshot)
Assert-True ($failure.overallStatus -eq 'FAIL') 'Known failing measurements must fail overall.'
foreach ($id in @('windowsVersion','osArchitecture','cpu','virtualization','physicalMemory','systemVolumeFreeSpace')) { Assert-Status $failure $id 'FAIL' }

$mixedSnapshot = New-Snapshot -OperatingSystem 'Microsoft Windows NT 6.3.9600.0' -WindowsBuild 9600 -FirmwareVirtualization $null
$mixed = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $mixedSnapshot)
Assert-True ($mixed.overallStatus -eq 'FAIL') 'A known failing requirement remains FAIL when an unrelated value is unknown.'
Assert-Status $mixed 'virtualization' 'UNKNOWN'
Assert-Status $mixed 'windowsVersion' 'FAIL'

$unknownSnapshot = New-Snapshot -OperatingSystem 'Microsoft Windows NT 10.0.0.0' -WindowsBuild 0 -Architecture 'Unknown' -CpuName $null -MemoryBytes $null -DiskFreeBytes $null -FirmwareVirtualization $null
$unknown = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $unknownSnapshot)
Assert-True ($unknown.overallStatus -eq 'UNKNOWN') 'Unknown-only fixture must not pass or fail.'
foreach ($id in @('windowsVersion','osArchitecture','cpu','virtualization','physicalMemory','systemVolumeFreeSpace')) { Assert-Status $unknown $id 'UNKNOWN' }

$unrecognizedOsSnapshot = New-Snapshot -OperatingSystem 'Unrecognized OS' -WindowsBuild 19045
$unrecognizedOs = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $unrecognizedOsSnapshot)
Assert-Status $unrecognizedOs 'windowsVersion' 'UNKNOWN'

$oldReport = New-Report (New-Snapshot)
$oldReport.host.Remove('systemVolumeFreeBytes')
$old = Get-AndroidDesktopLiteHostBaselineCheck -Report $oldReport
Assert-Status $old 'systemVolumeFreeSpace' 'UNKNOWN'
Assert-True ($old.overallStatus -eq 'UNKNOWN') 'A legacy report without disk space must not be treated as a complete pass.'

$amdSnapshot = New-Snapshot -CpuName 'AMD Ryzen 5 1600 Six-Core Processor'
$amd = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $amdSnapshot)
Assert-Status $amd 'cpu' 'PASS'

$modernIntelSnapshot = New-Snapshot -CpuName 'Intel(R) Core(TM) i7-1260P'
$modernIntel = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $modernIntelSnapshot)
Assert-Status $modernIntel 'cpu' 'PASS'

$unrecognizedCpuSnapshot = New-Snapshot -CpuName 'C:\Private\CPU-Model-Secret'
$unrecognized = Get-AndroidDesktopLiteHostBaselineCheck -Report (New-Report $unrecognizedCpuSnapshot)
Assert-Status $unrecognized 'cpu' 'UNKNOWN'
$unrecognizedJson = $unrecognized | ConvertTo-Json -Depth 8 -Compress
Assert-True (-not $unrecognizedJson.Contains('Private')) 'Raw or path-shaped CPU model must not be copied to the baseline result.'

$invalid = Copy-Report (New-Report (New-Snapshot))
$invalid.schemaVersion = 99
$invalidRejected = $false
try { $null = Get-AndroidDesktopLiteHostBaselineCheck -Report $invalid } catch { $invalidRejected = $true }
Assert-True $invalidRejected 'Unsupported source report schema must be rejected.'

$cliPath = Join-Path $root 'tools\Test-HostBaseline.ps1'
$fixtureId = [guid]::NewGuid().ToString('N')
$fixturePath = Join-Path $PSScriptRoot ('.host-baseline-' + $fixtureId + '.json')
try {
    [IO.File]::WriteAllText($fixturePath, ((New-Report (New-Snapshot)) | ConvertTo-Json -Depth 12), [Text.UTF8Encoding]::new($false))
    $cliOutput = & pwsh -NoLogo -NoProfile -File $cliPath -ReportPath $fixturePath
    $cliExit = $LASTEXITCODE
    Assert-True ($cliExit -eq 0) 'Baseline CLI should accept a valid local report.'
    $cliResult = ($cliOutput -join '') | ConvertFrom-Json
    Assert-True ($cliResult.overallStatus -eq 'PASS') 'Baseline CLI must return the assessed result.'
    Assert-True ($cliResult.checks.Count -eq 6) 'Baseline CLI must return all six checks.'
}
finally {
    Remove-Item -LiteralPath $fixturePath -Force -ErrorAction SilentlyContinue
}

$implementationText = (Get-Content -LiteralPath $baselinePath -Raw) + (Get-Content -LiteralPath $cliPath -Raw)
Assert-True ($implementationText -notmatch '(?i)\b(Invoke-WebRequest|Invoke-RestMethod|Start-BitsTransfer|Enable-WindowsOptionalFeature|Set-ItemProperty|Set-ExecutionPolicy)\b') 'Baseline implementation must not download data or change Windows settings.'

Write-Output 'PASS: Windows/architecture/CPU/virtualization/memory/storage pass-fail-unknown checks, compatibility, schema rejection, CLI, and no-mutation review.'
