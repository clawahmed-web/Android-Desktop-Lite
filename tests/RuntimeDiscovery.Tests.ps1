$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeDiscovery\RuntimeDiscovery.psm1'
Import-Module $modulePath -Force

$oldSdkRoot = [Environment]::GetEnvironmentVariable('ANDROID_SDK_ROOT', 'Process')
$oldAndroidHome = [Environment]::GetEnvironmentVariable('ANDROID_HOME', 'Process')
$temp = Join-Path $PSScriptRoot ('.adl-sdk-discovery-' + [guid]::NewGuid().ToString('N'))
$sdkA = Join-Path $temp 'sdk-a'
$sdkB = Join-Path $temp 'sdk-b'

try {
    $null = New-Item -ItemType Directory -Path $sdkA -Force
    $null = New-Item -ItemType Directory -Path $sdkB -Force

    [Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', $sdkA, 'Process')
    [Environment]::SetEnvironmentVariable('ANDROID_HOME', $sdkA, 'Process')
    $same = Resolve-AndroidDesktopLiteSdkRoot
    if (-not $same.success -or $same.code -ne 'SDK_ROOT_RESOLVED' -or
        $same.source -ne 'ANDROID_SDK_ROOT_AND_ANDROID_HOME' -or
        $same.sdkRoot -ne [System.IO.Path]::GetFullPath($sdkA)) {
        $diagnostic = $same | ConvertTo-Json -Compress -Depth 4
        throw "Matching Android SDK environment variables were not resolved. Resolver=$diagnostic"
    }

    [Environment]::SetEnvironmentVariable('ANDROID_HOME', $sdkB, 'Process')
    $ambiguous = Resolve-AndroidDesktopLiteSdkRoot
    if ($ambiguous.success -or $ambiguous.code -ne 'AMBIGUOUS_SDK_ROOT' -or $ambiguous.Contains('sdkRoot')) {
        $diagnostic = $ambiguous | ConvertTo-Json -Compress -Depth 4
        throw "Conflicting environment variables must fail closed without exposing a guessed path. Resolver=$diagnostic"
    }

    $explicit = Resolve-AndroidDesktopLiteSdkRoot -SdkRoot $sdkB
    if (-not $explicit.success -or $explicit.source -ne 'Explicit' -or
        $explicit.sdkRoot -ne [System.IO.Path]::GetFullPath($sdkB)) {
        $diagnostic = $explicit | ConvertTo-Json -Compress -Depth 4
        throw "An explicit SDK root must take precedence over conflicting environment variables. Resolver=$diagnostic"
    }

    [Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', '', 'Process')
    [Environment]::SetEnvironmentVariable('ANDROID_HOME', '', 'Process')
    $missing = Resolve-AndroidDesktopLiteSdkRoot
    if ($missing.success -or $missing.code -ne 'SDK_ROOT_NOT_CONFIGURED') {
        throw 'Missing SDK configuration must be reported without filesystem scanning.'
    }

    $relative = Resolve-AndroidDesktopLiteSdkRoot -SdkRoot '.\relative-sdk'
    if ($relative.success -or $relative.code -ne 'SDK_ROOT_UNAVAILABLE_OR_UNSAFE') {
        throw 'Relative SDK paths must be rejected.'
    }
    $junction = Join-Path $temp 'sdk-junction'
    $null = New-Item -ItemType Junction -Path $junction -Target $sdkA -ErrorAction Stop
    $reparse = Resolve-AndroidDesktopLiteSdkRoot -SdkRoot $junction
    if ($reparse.success -or $reparse.code -ne 'SDK_ROOT_UNAVAILABLE_OR_UNSAFE') {
        throw 'A reparse-point SDK root must be rejected.'
    }
}
finally {
    [Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', $oldSdkRoot, 'Process')
    [Environment]::SetEnvironmentVariable('ANDROID_HOME', $oldAndroidHome, 'Process')
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
