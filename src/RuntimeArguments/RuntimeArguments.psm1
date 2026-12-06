Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteLaunchProperty {
    param(
        [Parameter(Mandatory)][AllowNull()][object]$InputObject,
        [Parameter(Mandatory)][string]$Name
    )
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return ,$InputObject[$Name] }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    if ($property.Value -is [array]) { return ,$property.Value }
    return $property.Value
}

function New-AndroidDesktopLiteLaunchValidationResult {
    param(
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [Parameter(Mandatory)][string]$Message,
        [bool]$Success = $false,
        [object]$Request = $null
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = 'validate-launch-request'
        success = $Success
        code = $Code
        state = $State
        message = $Message
        request = $Request
    }
}

function Resolve-AndroidDesktopLiteLaunchPath {
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$Path,
        [Parameter(Mandatory)][ValidateSet('Directory', 'File')][string]$Kind,
        [Parameter(Mandatory)][string]$InvalidCode
    )
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path -match '[\x00\r\n*]') {
        return [pscustomobject]@{ success = $false; code = $InvalidCode; fullPath = $null }
    }
    if ($Path.StartsWith('\\', [System.StringComparison]::Ordinal) -or
        $Path.StartsWith('//', [System.StringComparison]::Ordinal)) {
        return [pscustomobject]@{ success = $false; code = 'PATH_NOT_LOCAL'; fullPath = $null }
    }
    if ($Path.Contains('?')) {
        return [pscustomobject]@{ success = $false; code = $InvalidCode; fullPath = $null }
    }
    if ($Path -match '(^|[\\/])\.\.([\\/]|$)') {
        return [pscustomobject]@{ success = $false; code = 'PATH_TRAVERSAL'; fullPath = $null }
    }
    try {
        if (-not [System.IO.Path]::IsPathFullyQualified($Path)) {
            return [pscustomobject]@{ success = $false; code = $InvalidCode; fullPath = $null }
        }
        $fullPath = [System.IO.Path]::GetFullPath($Path)
        $root = [System.IO.Path]::GetPathRoot($fullPath)
        if ($root -notmatch '^[A-Za-z]:\\$') {
            return [pscustomobject]@{ success = $false; code = 'PATH_NOT_LOCAL'; fullPath = $null }
        }
        if ($fullPath.Length -gt $root.Length) { $fullPath = $fullPath.TrimEnd([char[]]@('\', '/')) }
        $item = Get-Item -LiteralPath $fullPath -Force -ErrorAction Stop
        if ($Kind -eq 'Directory' -and -not $item.PSIsContainer) {
            return [pscustomobject]@{ success = $false; code = $InvalidCode; fullPath = $null }
        }
        if ($Kind -eq 'File' -and $item.PSIsContainer) {
            return [pscustomobject]@{ success = $false; code = $InvalidCode; fullPath = $null }
        }
        return [pscustomobject]@{ success = $true; code = 'OK'; fullPath = [string]$item.FullName }
    }
    catch {
        return [pscustomobject]@{ success = $false; code = $InvalidCode; fullPath = $null }
    }
}

function Test-AndroidDesktopLiteLaunchPathInsideRoot {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Root,
        [bool]$AllowRootItself = $false
    )
    $normalizedRoot = [System.IO.Path]::GetFullPath($Root).TrimEnd([char[]]@('\', '/'))
    $normalizedPath = [System.IO.Path]::GetFullPath($Path).TrimEnd([char[]]@('\', '/'))
    if ([string]::Equals($normalizedPath, $normalizedRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $AllowRootItself
    }
    $prefix = $normalizedRoot + [System.IO.Path]::DirectorySeparatorChar
    return $normalizedPath.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)
}

function Test-AndroidDesktopLiteLaunchPathReparsePoints {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Root
    )
    $rootPath = [System.IO.Path]::GetFullPath($Root).TrimEnd([char[]]@('\', '/'))
    $current = [System.IO.Path]::GetFullPath($Path)
    while ($true) {
        $item = Get-Item -LiteralPath $current -Force -ErrorAction Stop
        if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { return $false }
        if ([string]::Equals([System.IO.Path]::GetFullPath($item.FullName).TrimEnd([char[]]@('\', '/')), $rootPath, [System.StringComparison]::OrdinalIgnoreCase)) {
            return $true
        }
        $parent = [System.IO.Directory]::GetParent($item.FullName)
        if ($null -eq $parent -or -not (Test-AndroidDesktopLiteLaunchPathInsideRoot -Path $parent.FullName -Root $rootPath -AllowRootItself $true)) {
            return $false
        }
        $current = $parent.FullName
    }
}

function Test-AndroidDesktopLiteLaunchRequest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Request,
        [Parameter(Mandatory)][AllowEmptyCollection()][AllowEmptyString()][string[]]$AllowedArgumentTokens
    )

    $requiredNames = @('schemaVersion', 'runtimeRoot', 'executablePath', 'workingDirectory', 'guestImageRoot', 'guestImagePath', 'arguments')
    foreach ($name in $requiredNames) {
        if ($null -eq (Get-AndroidDesktopLiteLaunchProperty -InputObject $Request -Name $name)) {
            return New-AndroidDesktopLiteLaunchValidationResult -Code 'INVALID_REQUEST' -State 'blocked' -Message "Required field is missing: $name."
        }
    }
    if ([int](Get-AndroidDesktopLiteLaunchProperty -InputObject $Request -Name 'schemaVersion') -ne 1) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'INVALID_REQUEST' -State 'blocked' -Message 'The launch request schema version is unsupported.'
    }

    $propertyNames = if ($Request -is [System.Collections.IDictionary]) {
        @($Request.Keys | ForEach-Object { [string]$_ })
    } else {
        @($Request.PSObject.Properties | Where-Object { $_.MemberType -in @('NoteProperty', 'Property') } | ForEach-Object { [string]$_.Name })
    }
    foreach ($name in $propertyNames) {
        if ($name -notin $requiredNames) {
            return New-AndroidDesktopLiteLaunchValidationResult -Code 'INVALID_REQUEST' -State 'blocked' -Message "Unknown launch request field: $name."
        }
    }

    foreach ($token in $AllowedArgumentTokens) {
        if ([string]::IsNullOrWhiteSpace($token) -or $token -match '[\x00\r\n]') {
            return New-AndroidDesktopLiteLaunchValidationResult -Code 'INVALID_ARGUMENT_ALLOWLIST' -State 'blocked' -Message 'The adapter argument allowlist is malformed.'
        }
    }
    if (@($AllowedArgumentTokens | Select-Object -Unique).Count -ne @($AllowedArgumentTokens).Count) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'INVALID_ARGUMENT_ALLOWLIST' -State 'blocked' -Message 'The adapter argument allowlist contains duplicates.'
    }

    $arguments = Get-AndroidDesktopLiteLaunchProperty -InputObject $Request -Name 'arguments'
    if ($arguments -isnot [array]) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'MALFORMED_ARGUMENTS' -State 'blocked' -Message 'Arguments must be supplied as separate string tokens.'
    }
    foreach ($token in $arguments) {
        if ($token -isnot [string] -or [string]::IsNullOrWhiteSpace($token) -or $token -match '[\x00\r\n]') {
            return New-AndroidDesktopLiteLaunchValidationResult -Code 'MALFORMED_ARGUMENTS' -State 'blocked' -Message 'An argument token is malformed.'
        }
        if ($token -cnotin $AllowedArgumentTokens) {
            return New-AndroidDesktopLiteLaunchValidationResult -Code 'UNSUPPORTED_ARGUMENT' -State 'blocked' -Message 'The launch request contains an argument not approved by the runtime adapter.'
        }
    }

    $runtimeRoot = Resolve-AndroidDesktopLiteLaunchPath -Path ([string](Get-AndroidDesktopLiteLaunchProperty $Request 'runtimeRoot')) -Kind Directory -InvalidCode 'INVALID_RUNTIME_ROOT'
    if (-not $runtimeRoot.success) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code $runtimeRoot.code -State 'blocked' -Message 'The runtime root must be an existing local directory.'
    }
    $guestImageRoot = Resolve-AndroidDesktopLiteLaunchPath -Path ([string](Get-AndroidDesktopLiteLaunchProperty $Request 'guestImageRoot')) -Kind Directory -InvalidCode 'INVALID_GUEST_IMAGE_ROOT'
    if (-not $guestImageRoot.success) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code $guestImageRoot.code -State 'blocked' -Message 'The guest image root must be an existing local directory.'
    }

    $executable = Resolve-AndroidDesktopLiteLaunchPath -Path ([string](Get-AndroidDesktopLiteLaunchProperty $Request 'executablePath')) -Kind File -InvalidCode 'INVALID_EXECUTABLE_PATH'
    if (-not $executable.success) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code $executable.code -State 'blocked' -Message 'The runtime executable must be an existing local file.'
    }
    if ([System.IO.Path]::GetExtension($executable.fullPath) -ine '.exe') {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'INVALID_EXECUTABLE_PATH' -State 'blocked' -Message 'The runtime executable must be a Windows executable file.'
    }
    if (-not (Test-AndroidDesktopLiteLaunchPathInsideRoot -Path $executable.fullPath -Root $runtimeRoot.fullPath)) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'EXECUTABLE_OUTSIDE_RUNTIME_ROOT' -State 'blocked' -Message 'The runtime executable is outside the selected runtime root.'
    }

    $workingDirectory = Resolve-AndroidDesktopLiteLaunchPath -Path ([string](Get-AndroidDesktopLiteLaunchProperty $Request 'workingDirectory')) -Kind Directory -InvalidCode 'INVALID_WORKING_DIRECTORY'
    if (-not $workingDirectory.success) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code $workingDirectory.code -State 'blocked' -Message 'The working directory must be an existing local directory.'
    }
    if (-not (Test-AndroidDesktopLiteLaunchPathInsideRoot -Path $workingDirectory.fullPath -Root $runtimeRoot.fullPath -AllowRootItself $true)) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'WORKING_DIRECTORY_OUTSIDE_RUNTIME_ROOT' -State 'blocked' -Message 'The working directory is outside the selected runtime root.'
    }

    $guestImage = Resolve-AndroidDesktopLiteLaunchPath -Path ([string](Get-AndroidDesktopLiteLaunchProperty $Request 'guestImagePath')) -Kind File -InvalidCode 'INVALID_GUEST_IMAGE_PATH'
    if (-not $guestImage.success) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code $guestImage.code -State 'blocked' -Message 'The guest image must be an existing local file.'
    }
    if (-not (Test-AndroidDesktopLiteLaunchPathInsideRoot -Path $guestImage.fullPath -Root $guestImageRoot.fullPath)) {
        return New-AndroidDesktopLiteLaunchValidationResult -Code 'GUEST_IMAGE_OUTSIDE_SELECTED_ROOT' -State 'blocked' -Message 'The guest image is outside the selected guest image root.'
    }

    foreach ($pair in @(
        @{ path = $runtimeRoot.fullPath; root = $runtimeRoot.fullPath },
        @{ path = $executable.fullPath; root = $runtimeRoot.fullPath },
        @{ path = $workingDirectory.fullPath; root = $runtimeRoot.fullPath },
        @{ path = $guestImageRoot.fullPath; root = $guestImageRoot.fullPath },
        @{ path = $guestImage.fullPath; root = $guestImageRoot.fullPath }
    )) {
        try {
            if (-not (Test-AndroidDesktopLiteLaunchPathReparsePoints -Path $pair.path -Root $pair.root)) {
                return New-AndroidDesktopLiteLaunchValidationResult -Code 'REPARSE_POINT_NOT_ALLOWED' -State 'blocked' -Message 'Launch paths cannot traverse reparse points inside the selected roots.'
            }
        }
        catch {
            return New-AndroidDesktopLiteLaunchValidationResult -Code 'PATH_VALIDATION_FAILED' -State 'blocked' -Message 'A launch path could not be checked safely.'
        }
    }

    $validatedRequest = [pscustomobject]@{
        schemaVersion = 1
        runtimeRoot = $runtimeRoot.fullPath
        executablePath = $executable.fullPath
        workingDirectory = $workingDirectory.fullPath
        guestImageRoot = $guestImageRoot.fullPath
        guestImagePath = $guestImage.fullPath
        arguments = [string[]]@($arguments)
    }
    return New-AndroidDesktopLiteLaunchValidationResult -Code 'OK' -State 'validated' -Message 'The launch request passed validation; no process was started.' -Success $true -Request $validatedRequest
}

Export-ModuleMember -Function @('Test-AndroidDesktopLiteLaunchRequest')

