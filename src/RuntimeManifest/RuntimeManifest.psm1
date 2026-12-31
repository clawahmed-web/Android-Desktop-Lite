Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteManifestProperty {
    param(
        [Parameter(Mandatory)][AllowNull()][object]$InputObject,
        [Parameter(Mandatory)][string]$Name
    )
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return $InputObject[$Name] }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    if ($property.Value -is [array]) { return ,$property.Value }; return $property.Value
}

function Get-AndroidDesktopLiteManifestKeys {
    param([Parameter(Mandatory)][AllowNull()][object]$InputObject)
    if ($null -eq $InputObject) { return @() }
    if ($InputObject -is [System.Collections.IDictionary]) { return @($InputObject.Keys | ForEach-Object { [string]$_ }) }
    return @($InputObject.PSObject.Properties | ForEach-Object { $_.Name })
}

function Test-AndroidDesktopLiteManifestHttpsUrl {
    param([AllowNull()][object]$Value)
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value)) { return $false }
    if ($Value -match '[\\s\\p{C}]') { return $false }
    if (-not [System.Uri]::IsWellFormedUriString($Value, [System.UriKind]::Absolute)) { return $false }
    $uri = $null
    if (-not [System.Uri]::TryCreate($Value, [System.UriKind]::Absolute, [ref]$uri) -or $null -eq $uri) { return $false }
    return $uri.Scheme -eq 'https' -and
        -not [string]::IsNullOrWhiteSpace($uri.Host) -and
        [string]::IsNullOrEmpty($uri.UserInfo) -and
        [string]::IsNullOrEmpty($uri.Fragment)
}

function Test-AndroidDesktopLiteRuntimeManifest {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowNull()][object]$Manifest)

    $errors = [System.Collections.Generic.List[string]]::new()
    $allowedRoot = @('formatVersion', 'manifestId', 'components')
    if ($null -eq $Manifest -or
        ($Manifest -isnot [System.Collections.IDictionary] -and $Manifest -isnot [pscustomobject])) {
        $errors.Add('Manifest must be a JSON object.')
        return [pscustomobject]@{ isValid = $false; componentCount = 0; errors = $errors.ToArray() }
    }
    foreach ($key in Get-AndroidDesktopLiteManifestKeys $Manifest) {
        if ($key -notin $allowedRoot) { $errors.Add("Manifest has unsupported property '$key'.") }
    }
    foreach ($key in $allowedRoot) {
        if ($null -eq (Get-AndroidDesktopLiteManifestProperty $Manifest $key)) {
            $errors.Add("Manifest is missing required property '$key'.")
        }
    }

    $formatVersion = Get-AndroidDesktopLiteManifestProperty $Manifest 'formatVersion'
    if (($formatVersion -isnot [int] -and $formatVersion -isnot [long]) -or $formatVersion -ne 1) {
        $errors.Add('formatVersion must be integer 1.')
    }
    $manifestId = Get-AndroidDesktopLiteManifestProperty $Manifest 'manifestId'
    if ($manifestId -isnot [string] -or $manifestId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        $errors.Add('manifestId must be a lowercase hyphenated identifier.')
    }

    $componentValue = Get-AndroidDesktopLiteManifestProperty $Manifest 'components'
    if ($componentValue -isnot [array]) {
        $errors.Add('components must be an array.')
        $components = @()
    }
    else {
        $components = $componentValue
    }
    if ($components.Count -eq 0) { $errors.Add('components must contain at least one component.') }
    if ($components.Count -gt 128) { $errors.Add('components must not exceed 128 entries.') }

    $componentIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $componentRecords = [System.Collections.Generic.List[object]]::new()
    $hasGuest = $false
    $allowedComponent = @(
        'id', 'name', 'componentType', 'version', 'architecture', 'sourceUrl', 'downloadUrl',
        'sha256', 'licenseId', 'licenseUrl', 'exampleOnly', 'requiresComponentIds'
    )
    foreach ($component in $components) {
        if ($null -eq $component -or
            ($component -isnot [System.Collections.IDictionary] -and $component -isnot [pscustomobject])) {
            $errors.Add('Every component must be an object.')
            continue
        }
        foreach ($key in Get-AndroidDesktopLiteManifestKeys $component) {
            if ($key -notin $allowedComponent) { $errors.Add("Component has unsupported property '$key'.") }
        }
        foreach ($key in @(
            'id', 'name', 'componentType', 'version', 'architecture', 'sourceUrl', 'downloadUrl',
            'sha256', 'licenseId', 'licenseUrl', 'exampleOnly'
        )) {
            if ($null -eq (Get-AndroidDesktopLiteManifestProperty $component $key)) {
                $errors.Add("Component is missing required property '$key'.")
            }
        }

        $id = Get-AndroidDesktopLiteManifestProperty $component 'id'
        $name = Get-AndroidDesktopLiteManifestProperty $component 'name'
        $componentType = Get-AndroidDesktopLiteManifestProperty $component 'componentType'
        $version = Get-AndroidDesktopLiteManifestProperty $component 'version'
        $architecture = Get-AndroidDesktopLiteManifestProperty $component 'architecture'
        $sha256 = Get-AndroidDesktopLiteManifestProperty $component 'sha256'
        $licenseId = Get-AndroidDesktopLiteManifestProperty $component 'licenseId'
        $exampleOnly = Get-AndroidDesktopLiteManifestProperty $component 'exampleOnly'

        if ($id -isnot [string] -or $id -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
            $errors.Add('Component id must be a lowercase hyphenated identifier.')
        }
        elseif (-not $componentIds.Add($id)) {
            $errors.Add("Component id '$id' is duplicated.")
        }
        if ($name -isnot [string] -or [string]::IsNullOrWhiteSpace($name)) { $errors.Add('Component name must be a non-empty string.') }
        if ($componentType -notin @('guest', 'backend')) { $errors.Add('componentType must be guest or backend.') }
        elseif ($componentType -eq 'guest') { $hasGuest = $true }
        if ($version -isnot [string] -or [string]::IsNullOrWhiteSpace($version) -or $version -match '^(?i:latest|unknown|not pinned)$') { $errors.Add('Component version must be pinned as a specific non-empty value.') }
        if ($architecture -notin @('x86', 'x86_64', 'arm64', 'universal')) { $errors.Add('Component architecture is unsupported or missing.') }
        foreach ($urlField in @('sourceUrl', 'downloadUrl', 'licenseUrl')) {
            if (-not (Test-AndroidDesktopLiteManifestHttpsUrl (Get-AndroidDesktopLiteManifestProperty $component $urlField))) {
                $errors.Add("Component field '$urlField' must be an absolute HTTPS URL.")
            }
        }
        if ($sha256 -isnot [string] -or $sha256 -notmatch '^[A-Fa-f0-9]{64}$') {
            $errors.Add('Component sha256 must contain exactly 64 hexadecimal characters.')
        }
        elseif ([bool]$exampleOnly -and $sha256 -notmatch '^0{64}$') {
            $errors.Add('Synthetic example components must use the all-zero placeholder digest.')
        }
        elseif (-not [bool]$exampleOnly -and $sha256 -match '^0{64}$') {
            $errors.Add('An all-zero example digest cannot be used by a non-example manifest.')
        }
        if ($licenseId -isnot [string] -or [string]::IsNullOrWhiteSpace($licenseId)) { $errors.Add('Component licenseId must be a non-empty string.') }
        if ($exampleOnly -isnot [bool]) { $errors.Add('exampleOnly must be boolean.') }

        foreach ($urlField in @('sourceUrl', 'downloadUrl', 'licenseUrl')) {
            $urlValue = Get-AndroidDesktopLiteManifestProperty $component $urlField
            if (Test-AndroidDesktopLiteManifestHttpsUrl $urlValue) {
                $urlUri = $null
                $uriValid = [System.Uri]::TryCreate($urlValue, [System.UriKind]::Absolute, [ref]$urlUri)
                if ($uriValid) {
                    $isReservedExampleHost = $urlUri.Host.EndsWith('.invalid', [System.StringComparison]::OrdinalIgnoreCase)
                    if ([bool]$exampleOnly -and -not $isReservedExampleHost) {
                        $errors.Add('exampleOnly components must use reserved .invalid placeholder URLs.')
                    }
                    elseif (-not [bool]$exampleOnly -and $isReservedExampleHost) {
                        $errors.Add('Reserved .invalid URLs are allowed only for exampleOnly components.')
                    }
                }
            }
        }

        $requires = Get-AndroidDesktopLiteManifestProperty $component 'requiresComponentIds'
        if ($null -ne $requires) {
            if ($requires -isnot [array]) {
                $errors.Add('requiresComponentIds must be an array when supplied.')
            }
            else {
                $seenDependencies = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
                foreach ($dependency in $requires) {
                    if ($dependency -isnot [string] -or $dependency -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
                        $errors.Add('requiresComponentIds entries must be lowercase hyphenated identifiers.')
                    }
                    elseif (-not $seenDependencies.Add($dependency)) {
                        $errors.Add("Component '$id' has a duplicate dependency reference.")
                    }
                }
            }
        }
        $componentRecords.Add([pscustomobject]@{ id = $id; requires = $requires })
    }
    if ($components.Count -gt 0 -and -not $hasGuest) {
        $errors.Add('A runtime manifest must include at least one Android guest component; a backend alone is not a guest runtime.')
    }
    $dependencyMap = @{}
    foreach ($record in $componentRecords) { $dependencyMap[[string]$record.id] = @($record.requires) }
    foreach ($record in $componentRecords) {
        $startId = [string]$record.id
        $pending = [System.Collections.Generic.Stack[string]]::new()
        $visited = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($dependency in @($record.requires)) {
            if ($dependency -is [string] -and $componentIds.Contains($dependency)) { $pending.Push($dependency) }
        }
        $cycleFound = $false
        while ($pending.Count -gt 0 -and -not $cycleFound) {
            $current = $pending.Pop()
            if ($current -eq $startId) { $cycleFound = $true; break }
            if (-not $visited.Add($current)) { continue }
            foreach ($nextId in @($dependencyMap[$current])) {
                if ($nextId -is [string] -and $componentIds.Contains($nextId)) { $pending.Push($nextId) }
            }
        }
        if ($cycleFound) { $errors.Add("Component dependency cycle includes '$startId'.") }
    }

    foreach ($record in $componentRecords) {
        foreach ($dependency in @($record.requires)) {
            if ($dependency -is [string] -and -not $componentIds.Contains($dependency)) {
                $errors.Add("Component '$($record.id)' references missing component '$dependency'.")
            }
            if ($dependency -is [string] -and $dependency -eq $record.id) {
                $errors.Add("Component '$($record.id)' cannot depend on itself.")
            }
        }
    }

    return [pscustomobject]@{
        isValid = ($errors.Count -eq 0)
        componentCount = $components.Count
        errors = $errors.ToArray()
    }
}

Export-ModuleMember -Function 'Test-AndroidDesktopLiteRuntimeManifest'
