[CmdletBinding()]
param(
    [Parameter(Mandatory)][AllowEmptyString()][string]$SdkRoot,
    [Parameter(Mandatory)][AllowEmptyString()][string]$AvdDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-ReferenceItem {
    param([string]$Path, [switch]$Directory, [string]$MissingCode)

    if ($Path -notmatch '^[A-Za-z]:[\\/]' -or $Path -match '[\x00-\x1f<>|?*"]' -or
        $Path.Substring(2).Contains(':')) {
        throw 'UNSAFE_REFERENCE_PATH'
    }
    $parts = @($Path.Substring(3) -split '[\\/]' | Where-Object { $_ -ne '' })
    if (@($parts | Where-Object { $_ -match '[. ]$' }).Count -gt 0) {
        throw 'UNSAFE_REFERENCE_PATH'
    }

    $root = [System.IO.Path]::GetPathRoot($Path)
    if ([System.IO.DriveInfo]::new($root).DriveType -eq [System.IO.DriveType]::Network) {
        throw 'UNSAFE_REFERENCE_PATH'
    }
    $current = $root
    try {
        $attributes = [System.IO.File]::GetAttributes($current)
        foreach ($part in $parts) {
            if (($attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
                throw 'UNSAFE_REFERENCE_PATH'
            }
            $current = [System.IO.Path]::Combine($current, $part)
            $attributes = [System.IO.File]::GetAttributes($current)
        }
    }
    catch [System.IO.FileNotFoundException], [System.IO.DirectoryNotFoundException] {
        throw $MissingCode
    }

    if (($attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw 'UNSAFE_REFERENCE_PATH'
    }
    $isDirectory = ($attributes -band [System.IO.FileAttributes]::Directory) -ne 0
    if ($isDirectory -ne [bool]$Directory) { throw $MissingCode }
    return $current
}

function Read-ReferenceProperties {
    param([string]$File, [string[]]$Keys, [string]$InvalidCode)

    $properties = @{}
    $stream = [System.IO.File]::Open($File, 'Open', 'Read', 'Read')
    try {
        if ($stream.Length -gt 65536) { throw $InvalidCode }
        $encoding = [System.Text.UTF8Encoding]::new($false, $true)
        $reader = [System.IO.StreamReader]::new($stream, $encoding, $false)
        try {
            foreach ($line in ($reader.ReadToEnd().TrimStart([char]0xfeff) -split '\r?\n')) {
                if ($line -cmatch '^\s*([a-zA-Z0-9._-]+)\s*=\s*(.*?)\s*$') {
                    $key = $Matches[1]
                    $value = $Matches[2]
                    if ($key -cin $Keys) {
                        if ($properties.ContainsKey($key)) { throw $InvalidCode }
                        $properties[$key] = $value
                    }
                    elseif ($key -match '^image\.sysdir\.') {
                        throw $InvalidCode
                    }
                }
            }
        }
        catch [System.Text.DecoderFallbackException] {
            throw $InvalidCode
        }
        finally {
            $reader.Dispose()
        }
    }
    finally {
        $stream.Dispose()
    }
    return $properties
}

function Read-ReferencePackage {
    param([string]$Directory, [string]$ExpectedPath, [string]$InvalidCode, [string[]]$AdditionalKeys = @())

    $file = Get-ReferenceItem (Join-Path $Directory 'source.properties') -MissingCode $InvalidCode
    $properties = Read-ReferenceProperties $file (@('Pkg.Revision', 'Pkg.Path') + $AdditionalKeys) $InvalidCode
    if ($properties['Pkg.Revision'] -cnotmatch '^[0-9]{1,5}(\.[0-9]{1,5}){0,3}$' -or
        ($properties.ContainsKey('Pkg.Path') -and $properties['Pkg.Path'] -cne $ExpectedPath)) {
        throw $InvalidCode
    }
    return $properties
}

$report = [ordered]@{
    schemaVersion = 1
    code = 'REFERENCE_IO_FAILED'
    metadataComplete = $false
    emulatorRevision = $null
    platformToolsRevision = $null
    systemImagePackage = $null
    systemImageRevision = $null
    androidApiLevel = $null
    abi = $null
    liveGuestTest = 'NOT_RUN'
}

try {
    $sdk = Get-ReferenceItem $SdkRoot -Directory -MissingCode 'SDK_NOT_FOUND'
    $avd = Get-ReferenceItem $AvdDirectory -Directory -MissingCode 'AVD_NOT_FOUND'
    $emulatorExe = Get-ReferenceItem (Join-Path $sdk 'emulator\emulator.exe') -MissingCode 'EMULATOR_NOT_FOUND'
    $adbExe = Get-ReferenceItem (Join-Path $sdk 'platform-tools\adb.exe') -MissingCode 'PLATFORM_TOOLS_NOT_FOUND'

    $avdConfig = Get-ReferenceItem (Join-Path $avd 'config.ini') -MissingCode 'AVD_CONFIG_INVALID'
    $config = Read-ReferenceProperties $avdConfig @('image.sysdir.1', 'abi.type', 'tag.id', 'PlayStore.enabled') 'AVD_CONFIG_INVALID'
    if ($config['image.sysdir.1'] -cnotmatch '^system-images[\\/]android-([1-9][0-9]{0,2})[\\/]default[\\/]x86_64[\\/]?$') {
        throw 'AVD_IMAGE_UNSUPPORTED'
    }
    $api = $Matches[1]
    if (($config.ContainsKey('abi.type') -and $config['abi.type'] -cne 'x86_64') -or
        ($config.ContainsKey('tag.id') -and $config['tag.id'] -cne 'default') -or
        ($config.ContainsKey('PlayStore.enabled') -and $config['PlayStore.enabled'] -ine 'false')) {
        throw 'AVD_IMAGE_UNSUPPORTED'
    }

    $imagePackage = "system-images;android-$api;default;x86_64"
    $imageDirectory = Join-Path $sdk "system-images\android-$api\default\x86_64"
    $null = Get-ReferenceItem (Join-Path $imageDirectory 'system.img') -MissingCode 'SYSTEM_IMAGE_NOT_FOUND'
    $imageKeys = @('AndroidVersion.ApiLevel', 'SystemImage.Abi', 'SystemImage.TagId', 'AndroidVersion.CodeName')
    $image = Read-ReferencePackage $imageDirectory $imagePackage 'SYSTEM_IMAGE_METADATA_INVALID' $imageKeys
    if ($image['AndroidVersion.ApiLevel'] -cne $api -or $image['SystemImage.Abi'] -cne 'x86_64' -or
        $image['SystemImage.TagId'] -cne 'default' -or
        ($image.ContainsKey('AndroidVersion.CodeName') -and $image['AndroidVersion.CodeName'] -cnotin @('', 'REL'))) {
        throw 'SYSTEM_IMAGE_METADATA_INVALID'
    }

    $emulator = Read-ReferencePackage (Split-Path $emulatorExe -Parent) 'emulator' 'EMULATOR_METADATA_INVALID'
    $platformTools = Read-ReferencePackage (Split-Path $adbExe -Parent) 'platform-tools' 'PLATFORM_TOOLS_METADATA_INVALID'

    $report.code = 'REFERENCE_METADATA_COMPLETE'
    $report.metadataComplete = $true
    $report.emulatorRevision = $emulator['Pkg.Revision']
    $report.platformToolsRevision = $platformTools['Pkg.Revision']
    $report.systemImagePackage = $imagePackage
    $report.systemImageRevision = $image['Pkg.Revision']
    $report.androidApiLevel = [int]$api
    $report.abi = 'x86_64'
}
catch {
    $safeCodes = @(
        'UNSAFE_REFERENCE_PATH', 'SDK_NOT_FOUND', 'AVD_NOT_FOUND', 'EMULATOR_NOT_FOUND',
        'PLATFORM_TOOLS_NOT_FOUND', 'AVD_CONFIG_INVALID', 'AVD_IMAGE_UNSUPPORTED', 'SYSTEM_IMAGE_NOT_FOUND',
        'EMULATOR_METADATA_INVALID', 'PLATFORM_TOOLS_METADATA_INVALID', 'SYSTEM_IMAGE_METADATA_INVALID'
    )
    if ($_.Exception.Message -cin $safeCodes) { $report.code = $_.Exception.Message }
}

$report | ConvertTo-Json -Compress
if ($report.metadataComplete) { exit 0 }
exit 1
