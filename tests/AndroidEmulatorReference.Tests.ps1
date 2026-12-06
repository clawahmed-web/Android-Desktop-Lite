$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$tool = Join-Path $PSScriptRoot '../tools/Test-AndroidEmulatorReference.ps1'
$temp = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath())
$fixtureName = 'adl-reference-private-' + [guid]::NewGuid().ToString('N')
$fixture = Join-Path $temp $fixtureName
$sdk = Join-Path $fixture 'SDK with spaces'
$avd = Join-Path $fixture 'private-test.avd'
$image = Join-Path $sdk 'system-images/android-36/default/x86_64'
$avdConfig = Join-Path $avd 'config.ini'
$package = Join-Path $image 'source.properties'
$emulatorMetadata = Join-Path $sdk 'emulator/source.properties'

function Save-FixtureText {
    param([string]$Path, [string[]]$Lines)
    [System.IO.File]::WriteAllLines($Path, $Lines, [System.Text.UTF8Encoding]::new($false))
}

function Assert-Reference {
    param([string]$ExpectedCode, [string]$InputSdk = $sdk, [string]$InputAvd = $avd)
    $json = @(& $tool -SdkRoot $InputSdk -AvdDirectory $InputAvd)
    $exitCode = $LASTEXITCODE
    if ($json.Count -ne 1) { throw 'Expected one JSON record.' }
    $report = $json[0] | ConvertFrom-Json
    $expectedSuccess = $ExpectedCode -eq 'REFERENCE_METADATA_COMPLETE'
    $expectedExit = if ($expectedSuccess) { 0 } else { 1 }
    if ($report.schemaVersion -ne 1 -or $report.code -ne $ExpectedCode -or
        $report.metadataComplete -ne $expectedSuccess -or $exitCode -ne $expectedExit -or
        $report.liveGuestTest -ne 'NOT_RUN') {
        throw "Expected $ExpectedCode, got $($report.code) and exit code $exitCode."
    }
    if ($json[0] -match 'adl-reference-private|private-test|private-ignored-value|SDK with spaces') {
        throw 'Reference report exposes a path, name, or raw metadata.'
    }
    if (-not $expectedSuccess -and ($null -ne $report.emulatorRevision -or $null -ne $report.systemImagePackage)) {
        throw 'Incomplete metadata must not return a successful or partial package inventory.'
    }
    return $report
}

$configLines = @(
    'AvdId=private-test',
    'image.sysdir.1=system-images\android-36\default\x86_64\',
    'abi.type=x86_64',
    'tag.id=default',
    'PlayStore.enabled=false',
    'custom.ignored=private-ignored-value'
)
$imageLines = @(
    'AndroidVersion.ApiLevel=36',
    'SystemImage.Abi=x86_64',
    'SystemImage.TagId=default',
    'Pkg.Revision=3',
    'Pkg.Path=system-images;android-36;default;x86_64'
)

try {
    foreach ($directory in @($avd, $image, (Join-Path $sdk 'emulator'), (Join-Path $sdk 'platform-tools'))) {
        $null = New-Item -ItemType Directory -Path $directory -Force
    }
    Save-FixtureText $avdConfig $configLines
    Save-FixtureText $package $imageLines
    Save-FixtureText $emulatorMetadata @('Pkg.Revision=36.1.2', 'Pkg.Path=emulator')
    Save-FixtureText (Join-Path $sdk 'platform-tools/source.properties') @('Pkg.Revision=37.0.1', 'Pkg.Path=platform-tools')
    foreach ($file in @('emulator/emulator.exe', 'platform-tools/adb.exe', 'system-images/android-36/default/x86_64/system.img')) {
        [System.IO.File]::WriteAllBytes((Join-Path $sdk $file), [byte[]]@(1, 2, 3))
    }

    $checked = @($avdConfig, $package, $emulatorMetadata, (Join-Path $sdk 'emulator/emulator.exe'))
    $before = @(Get-FileHash -LiteralPath $checked | ForEach-Object Hash)
    $inventory = Assert-Reference 'REFERENCE_METADATA_COMPLETE'
    if ($inventory.emulatorRevision -ne '36.1.2' -or $inventory.platformToolsRevision -ne '37.0.1' -or
        $inventory.systemImageRevision -ne '3' -or $inventory.androidApiLevel -ne 36 -or
        $inventory.systemImagePackage -ne 'system-images;android-36;default;x86_64' -or $inventory.abi -ne 'x86_64') {
        throw 'The reference inventory was not decoded as expected.'
    }
    $after = @(Get-FileHash -LiteralPath $checked | ForEach-Object Hash)
    if (($before -join ':') -ne ($after -join ':')) { throw 'The probe modified the fixtures.' }

    $null = Assert-Reference 'SDK_NOT_FOUND' -InputSdk (Join-Path $fixture 'missing-sdk')
    $null = Assert-Reference 'AVD_NOT_FOUND' -InputAvd (Join-Path $fixture 'missing-avd')
    $null = Assert-Reference 'UNSAFE_REFERENCE_PATH' -InputSdk '\\invalid-host\private-share'
    $null = Assert-Reference 'UNSAFE_REFERENCE_PATH' -InputAvd ($fixture + '\..\private-test.avd')
    $null = Assert-Reference 'UNSAFE_REFERENCE_PATH' -InputAvd ($avd + ':metadata')

    foreach ($badImage in @(
        'system-images/android-36/google_apis/x86_64',
        'system-images/android-36/default/arm64-v8a',
        'system-images/android-36/default/x86_64/../../private',
        'C:\private\system-images\android-36\default\x86_64'
    )) {
        Save-FixtureText $avdConfig @("image.sysdir.1=$badImage")
        $null = Assert-Reference 'AVD_IMAGE_UNSUPPORTED'
    }
    Save-FixtureText $avdConfig @('image.sysdir.1=system-images/android-37/default/x86_64')
    $null = Assert-Reference 'SYSTEM_IMAGE_NOT_FOUND'
    Save-FixtureText $avdConfig ($configLines + 'image.sysdir.2=private-ignored-value')
    $null = Assert-Reference 'AVD_CONFIG_INVALID'
    Save-FixtureText $avdConfig ($configLines + 'image.sysdir.1=private-ignored-value')
    $null = Assert-Reference 'AVD_CONFIG_INVALID'
    Save-FixtureText $avdConfig @('x' * 65537)
    $null = Assert-Reference 'AVD_CONFIG_INVALID'
    Save-FixtureText $avdConfig $configLines

    Save-FixtureText $package ($imageLines -replace 'AndroidVersion.ApiLevel=36', 'AndroidVersion.ApiLevel=35')
    $null = Assert-Reference 'SYSTEM_IMAGE_METADATA_INVALID'
    Save-FixtureText $package $imageLines
    Save-FixtureText $emulatorMetadata @('Pkg.Revision=private-ignored-value')
    $null = Assert-Reference 'EMULATOR_METADATA_INVALID'
    Save-FixtureText $emulatorMetadata @('Pkg.Revision=36.1.2', 'Pkg.Path=emulator')

    $junction = Join-Path $fixture 'sdk-junction'
    try {
        $null = New-Item -ItemType Junction -Path $junction -Target $sdk
    }
    catch [System.UnauthorizedAccessException], [System.ComponentModel.Win32Exception] {
        if ($_.Exception -is [System.ComponentModel.Win32Exception] -and
            $_.Exception.NativeErrorCode -notin @(5, 1314)) { throw }
        Write-Output 'NOT RUN: junction fixture creation was denied by the host.'
        $junction = $null
    }
    if ($null -ne $junction) {
        try {
            $null = Assert-Reference 'UNSAFE_REFERENCE_PATH' -InputSdk $junction
        }
        finally {
            Remove-Item -LiteralPath $junction -Force
        }
        Write-Output 'PASS: the reference probe rejected the junction fixture.'
    }

    Write-Output 'PASS: installed reference metadata, input boundaries, file integrity, and sanitized outcomes.'
}
finally {
    $absoluteFixture = [System.IO.Path]::GetFullPath($fixture)
    $expectedFixture = [System.IO.Path]::Combine($temp, $fixtureName)
    if ($absoluteFixture -cne $expectedFixture -or $fixtureName -notmatch '^adl-reference-private-[a-f0-9]{32}$') {
        throw 'Unexpected fixture cleanup target.'
    }
    if (Test-Path -LiteralPath $absoluteFixture) {
        Remove-Item -LiteralPath $absoluteFixture -Recurse -Force
    }
}
