Set-StrictMode -Version Latest

function Test-AndroidDesktopLiteSafeLocalDirectory {
    param([Parameter(Mandatory)][string]$Path)

    if ($Path -notmatch '^[A-Za-z]:[\\/]' -or $Path -match '[\x00-\x1f<>|?*"]' -or $Path.Substring(2).Contains(':')) {
        return $false
    }
    try {
        $full = [System.IO.Path]::GetFullPath($Path)
        $root = [System.IO.Path]::GetPathRoot($full)
        $drive = [System.IO.DriveInfo]::new($root)
        if ($drive.DriveType -eq [System.IO.DriveType]::Network) { return $false }
        $current = $root
        $attributes = [System.IO.File]::GetAttributes($current)
        if (($attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { return $false }
        foreach ($part in @($full.Substring($root.Length) -split '[\\/]' | Where-Object { $_ })) {
            if ($part -match '[. ]$') { return $false }
            $current = [System.IO.Path]::Combine($current, $part)
            $attributes = [System.IO.File]::GetAttributes($current)
            if (($attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { return $false }
        }
        return (($attributes -band [System.IO.FileAttributes]::Directory) -ne 0)
    }
    catch {
        return $false
    }
}

function Resolve-AndroidDesktopLiteSdkRoot {
    [CmdletBinding()]
    param([AllowNull()][AllowEmptyString()][string]$SdkRoot)

    $explicit = -not [string]::IsNullOrWhiteSpace($SdkRoot)
    $androidSdkRoot = [Environment]::GetEnvironmentVariable('ANDROID_SDK_ROOT', 'Process')
    $androidHome = [Environment]::GetEnvironmentVariable('ANDROID_HOME', 'Process')

    if ($explicit) {
        $candidate = $SdkRoot
        $source = 'Explicit'
    }
    elseif (-not [string]::IsNullOrWhiteSpace($androidSdkRoot) -and
            -not [string]::IsNullOrWhiteSpace($androidHome)) {
        try {
            $trimSeparators = [char[]]@([char]92, [char]47)
            $left = [System.IO.Path]::GetFullPath($androidSdkRoot).TrimEnd($trimSeparators)
            $right = [System.IO.Path]::GetFullPath($androidHome).TrimEnd($trimSeparators)
        }
        catch {
            return [ordered]@{ success = $false; code = 'SDK_PATH_INVALID'; source = 'Environment' }
        }
        if (-not [string]::Equals($left, $right, [System.StringComparison]::OrdinalIgnoreCase)) {
            return [ordered]@{ success = $false; code = 'AMBIGUOUS_SDK_ROOT'; source = 'Environment' }
        }
        $candidate = $androidSdkRoot
        $source = 'ANDROID_SDK_ROOT_AND_ANDROID_HOME'
    }
    elseif (-not [string]::IsNullOrWhiteSpace($androidSdkRoot)) {
        $candidate = $androidSdkRoot
        $source = 'ANDROID_SDK_ROOT'
    }
    elseif (-not [string]::IsNullOrWhiteSpace($androidHome)) {
        $candidate = $androidHome
        $source = 'ANDROID_HOME'
    }
    else {
        return [ordered]@{ success = $false; code = 'SDK_ROOT_NOT_CONFIGURED'; source = 'None' }
    }

    if (-not (Test-AndroidDesktopLiteSafeLocalDirectory -Path $candidate)) {
        return [ordered]@{ success = $false; code = 'SDK_ROOT_UNAVAILABLE_OR_UNSAFE'; source = $source }
    }
    return [ordered]@{
        success = $true
        code = 'SDK_ROOT_RESOLVED'
        source = $source
        sdkRoot = [System.IO.Path]::GetFullPath($candidate)
    }
}

function Get-AndroidDesktopLiteSdkInventory {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$SdkRoot)

    if (-not (Test-AndroidDesktopLiteSafeLocalDirectory -Path $SdkRoot)) {
        return [ordered]@{ success = $false; code = 'SDK_ROOT_UNAVAILABLE_OR_UNSAFE' }
    }
    $root = [System.IO.Path]::GetFullPath($SdkRoot)
    $components = [ordered]@{}
    $componentStates = [ordered]@{}
    foreach ($name in @('platform-tools', 'platforms', 'build-tools', 'cmdline-tools', 'emulator')) {
        $candidate = Join-Path $root $name
        $present = $false
        $state = 'Missing'
        try {
            if (Test-Path -LiteralPath $candidate) {
                $attributes = [System.IO.File]::GetAttributes($candidate)
                if (($attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
                    $state = 'RejectedReparsePoint'
                }
                elseif (($attributes -band [System.IO.FileAttributes]::Directory) -eq 0) {
                    $state = 'RejectedNotDirectory'
                }
                else {
                    $present = $true
                    $state = 'Present'
                }
            }
        }
        catch { $state = 'Unreadable' }
        $components[$name] = $present
        $componentStates[$name] = $state
    }
    return [ordered]@{
        success = $true
        code = 'SDK_INVENTORY_READ'
        components = $components
        componentStates = $componentStates
        note = 'Presence-only inventory; does not execute SDK tools or verify package versions.'
    }
}

Export-ModuleMember -Function Resolve-AndroidDesktopLiteSdkRoot, Get-AndroidDesktopLiteSdkInventory
