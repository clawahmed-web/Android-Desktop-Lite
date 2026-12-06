$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$modulePath = Join-Path $root 'src\SafeDiagnostics\SafeDiagnosticReport.psm1'
$schemaPath = Join-Path $root 'docs\schemas\safe-diagnostic-report.schema.json'
Import-Module $modulePath -Force

function Assert-True {
    param([bool]$Value, [string]$Message)
    if (-not $Value) { throw $Message }
}

function Assert-KeysExactly {
    param([object]$Value, [string[]]$Expected, [string]$Message)
    if ($Value -is [System.Collections.IDictionary]) { $actual = @($Value.Keys | ForEach-Object { [string]$_ } | Sort-Object) }
    else { $actual = @($Value.PSObject.Properties.Name | Sort-Object) }
    $expectedSorted = @($Expected | Sort-Object)
    if (($actual -join ',') -ne ($expectedSorted -join ',')) { throw $Message }
}

function New-SourceReport {
    $report = [ordered]@{
        schemaVersion = 1
        capturedAtUtc = '2026-12-06T00:00:00Z'
        host = [ordered]@{
            operatingSystem = 'Microsoft Windows NT 10.0.26200.0'
            windowsBuild = 26200
            osArchitecture = 'X64'
            cpu = [ordered]@{ model = 'Intel Core i5-12450HX'; logicalProcessorCount = 12 }
            physicalMemoryBytes = 17179869184
            virtualization = [ordered]@{ firmwareEnabled = $false; hypervisorPresent = $true; windowsHypervisorPlatformState = 'Enabled' }
            gpuAdapters = @([ordered]@{ name = 'NVIDIA GeForce RTX'; driverVersion = '32.0.15.7216'; adapterRamBytes = 8589934592 })
            androidTools = [ordered]@{ adb = 'C:\Android\platform-tools\adb.exe'; emulator = $null; sdkmanager = $null; avdmanager = $null }
            limitations = @()
        }
        username = 'Hassan'
        accessToken = 'TOP_SECRET_TOKEN_SENTINEL'
        pairingCredential = 'PAIRING_SECRET_SENTINEL'
        apkContents = 'APK_CONTENT_SENTINEL'
        apkPath = 'C:\Users\Hassan\Downloads\private-app.apk'
        personalDirectory = 'C:\Users\Hassan\Documents\'
    }
    $report.host.userName = 'Hassan'
    $report.host.pairingToken = 'HOST_PAIRING_SECRET_SENTINEL'
    $report.host.apkPath = 'C:\Users\Hassan\private-app.apk'
    $report.host.fullPath = 'C:\Users\Hassan\Android\platform-tools\adb.exe'
    $report.host.limitations = @('host.cpu.model: C:\Users\Hassan\private-folder; token=LIMITATION_SECRET')
    return $report
}

$schema = Get-Content -LiteralPath $schemaPath -Raw | ConvertFrom-Json
Assert-True ($schema.properties.reportVersion.const -eq 1) 'Safe report schema must be versioned.'
Assert-True ($schema.additionalProperties -eq $false) 'Safe report must reject unknown output properties.'
Assert-True ($schema.properties.host.additionalProperties -eq $false) 'Safe host report must reject unknown output properties.'

$source = New-SourceReport
$safe = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $source
$safeJson = $safe | ConvertTo-Json -Depth 10 -Compress
Assert-KeysExactly $safe @('reportVersion','sourceSchemaVersion','createdAtUtc','host','unknownFields') 'Top-level safe report has unexpected or missing keys.'
Assert-KeysExactly $safe.host @('operatingSystem','windowsBuild','osArchitecture','cpu','physicalMemoryBytes','virtualization','gpuAdapters','androidTools') 'Safe host report has unexpected or missing keys.'
Assert-KeysExactly $safe.host.androidTools @('adbDetected','emulatorDetected','sdkmanagerDetected','avdmanagerDetected') 'Tool summary must contain only detection booleans.'
Assert-KeysExactly $safe.host.virtualization @('firmwareEnabled','hypervisorPresent','windowsHypervisorPlatformState') 'Safe virtualization report has an unexpected shape.'
Assert-KeysExactly $safe.host.gpuAdapters[0] @('name','driverVersion','adapterRamBytes') 'Safe GPU row has an unexpected shape.'
Assert-True ($safe.host.androidTools.adbDetected -eq $true) 'A present tool must be represented as detected.'
Assert-True ($safe.host.androidTools.emulatorDetected -eq $false) 'A missing tool must be represented as not detected.'
Assert-True ($safe.unknownFields.Count -eq 0) 'Complete safe fixture must not report unknown fields.'

$sensitiveValues = @('Hassan','TOP_SECRET_TOKEN_SENTINEL','PAIRING_SECRET_SENTINEL','APK_CONTENT_SENTINEL','private-app.apk','C:\Users\Hassan','HOST_PAIRING_SECRET_SENTINEL','LIMITATION_SECRET','C:\Android\platform-tools\adb.exe')
foreach ($value in $sensitiveValues) {
    Assert-True (-not $safeJson.Contains($value)) "Sensitive value leaked into safe report: $value"
}

$partialSource = New-SourceReport
$partialSource.host.cpu.model = $null
$partialSource.host.physicalMemoryBytes = $null
$partialSource.host.virtualization.firmwareEnabled = $null
$partialSource.host.virtualization.hypervisorPresent = $null
$partialSource.host.virtualization.windowsHypervisorPlatformState = $null
$partialSource.host.gpuAdapters = $null
$partial = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $partialSource
Assert-True ($null -eq $partial.host.gpuAdapters) 'Unknown GPU list must stay null.'
Assert-True (@($partial.unknownFields | Where-Object { $_ -eq 'host.cpu.model' }).Count -eq 1) 'Unknown CPU model must be recorded by field name only.'
Assert-True (@($partial.unknownFields | Where-Object { $_ -eq 'host.gpuAdapters' }).Count -eq 1) 'Unknown GPU list must be recorded by field name only.'
$unknownPattern = $schema.properties.unknownFields.items.pattern
foreach ($field in $partial.unknownFields) { Assert-True ([regex]::IsMatch($field, $unknownPattern)) 'Unknown field identifiers must match the safe schema pattern.' }
Assert-True (-not [regex]::IsMatch('C:\Users\Hassan\private-folder', $unknownPattern)) 'Filesystem paths must not match unknown-field schema.'
$partialJson = $partial | ConvertTo-Json -Depth 10 -Compress
Assert-True (-not $partialJson.Contains('Hassan')) 'Partial safe report must still omit user identity.'

$unsafeSource = New-SourceReport
$unsafeSource.host.cpu.model = 'C:\Users\Hassan\private-folder'
$unsafeSource.host.gpuAdapters[0].name = 'GPU token=SECRET_GPU_SENTINEL'
$unsafeSource.host.virtualization.windowsHypervisorPlatformState = 'password=SECRET_STATE'
$unsafe = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $unsafeSource
$unsafeJson = $unsafe | ConvertTo-Json -Depth 10 -Compress
Assert-True (-not $unsafeJson.Contains('Hassan')) 'Path-shaped hardware labels must be redacted.'
Assert-True (-not $unsafeJson.Contains('SECRET_GPU_SENTINEL')) 'Token-shaped GPU labels must be redacted.'
Assert-True (-not $unsafeJson.Contains('SECRET_STATE')) 'Credential-shaped feature states must be redacted.'
Assert-True (@($unsafe.unknownFields | Where-Object { $_ -eq 'host.cpu.model' }).Count -eq 1) 'Redacted CPU labels must be reported by field path only.'

$emptyGpuSource = New-SourceReport
$emptyGpuSource.host.gpuAdapters = @()
$emptyGpu = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $emptyGpuSource
Assert-True ($emptyGpu.host.gpuAdapters -is [System.Array] -and $emptyGpu.host.gpuAdapters.Count -eq 0) 'Known empty GPU list must remain an empty array.'
Assert-True (@($emptyGpu.unknownFields | Where-Object { $_ -eq 'host.gpuAdapters' }).Count -eq 0) 'Known empty GPU list must not be labeled unknown.'

$unsupported = New-SourceReport
$unsupported.schemaVersion = 2
$rejected = $false
try { $null = ConvertTo-AndroidDesktopLiteSafeDiagnosticReport -Report $unsupported } catch { $rejected = $true }
Assert-True $rejected 'Unsupported source report versions must fail safely.'

$cliPath = Join-Path $root 'tools\New-SafeDiagnosticReport.ps1'
$fixtureId = [guid]::NewGuid().ToString('N')
$cliInputPath = Join-Path $PSScriptRoot ('.safe-diagnostic-' + $fixtureId + '-input.json')
$cliOutputPath = Join-Path $PSScriptRoot ('.safe-diagnostic-' + $fixtureId + '-output.json')
try {
    [IO.File]::WriteAllText($cliInputPath, ($source | ConvertTo-Json -Depth 12), [Text.UTF8Encoding]::new($false))
    $cliSummary = & pwsh -NoLogo -NoProfile -File $cliPath -InputPath $cliInputPath -OutputPath $cliOutputPath
    $cliExit = $LASTEXITCODE
    Assert-True ($cliExit -eq 0) 'CLI should create a local safe diagnostic report.'
    $summary = ($cliSummary -join '') | ConvertFrom-Json
    Assert-True ($summary.status -eq 'PASS') 'CLI must return a generic PASS summary.'
    $cliJson = Get-Content -LiteralPath $cliOutputPath -Raw
    $cliReport = $cliJson | ConvertFrom-Json
    Assert-True ($cliReport.reportVersion -eq 1) 'CLI output must be parseable version 1 JSON.'
    foreach ($value in $sensitiveValues) { Assert-True (-not $cliJson.Contains($value)) "CLI leaked sensitive value: $value" }

    $beforeHash = (Get-FileHash -LiteralPath $cliInputPath -Algorithm SHA256).Hash
    $samePathSummary = & pwsh -NoLogo -NoProfile -File $cliPath -InputPath $cliInputPath -OutputPath $cliInputPath
    $samePathExit = $LASTEXITCODE
    $afterHash = (Get-FileHash -LiteralPath $cliInputPath -Algorithm SHA256).Hash
    Assert-True ($samePathExit -eq 2) 'CLI must reject overwriting its input file.'
    Assert-True ($beforeHash -eq $afterHash) 'Rejected output path must leave the input report unchanged.'

    $networkSummary = & pwsh -NoLogo -NoProfile -File $cliPath -InputPath '\\example.invalid\share\report.json'
    $networkExit = $LASTEXITCODE
    Assert-True ($networkExit -eq 2) 'CLI must reject UNC input without reading from a network share.'
}
finally {
    Remove-Item -LiteralPath $cliInputPath, $cliOutputPath -Force -ErrorAction SilentlyContinue
}
Write-Output 'PASS: diagnostic allowlist, strict structure, path and secret redaction, APK/credential omission, and null-state reporting.'
