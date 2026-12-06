Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteInventoryProperty {
    param(
        [object]$InputObject,
        [string]$Name
    )

    if ($null -eq $InputObject) {
        return $null
    }

    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) {
            return $InputObject[$Name]
        }
        return $null
    }

    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) {
        return $null
    }
    return $property.Value
}

function Test-AndroidDesktopLiteLicenseInventory {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$Inventory
    )

    $errors = [System.Collections.Generic.List[string]]::new()
    $licenseStates = @('unreviewed', 'in-progress', 'approved', 'rejected')
    $redistributionStates = @('not-evaluated', 'evaluation-only', 'approved', 'prohibited')

    $formatVersion = Get-AndroidDesktopLiteInventoryProperty $Inventory 'formatVersion'
    if ($null -eq $formatVersion -or [int]$formatVersion -ne 1) {
        $errors.Add('formatVersion must be 1.')
    }

    $componentsValue = Get-AndroidDesktopLiteInventoryProperty $Inventory 'components'
    $components = @($componentsValue)
    if ($components.Count -eq 0 -or ($components.Count -eq 1 -and $null -eq $components[0])) {
        $errors.Add('components must contain at least one entry.')
        $components = @()
    }

    $seenIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $requiredProperties = @(
        'id', 'name', 'version', 'sourceUrl', 'licenseId', 'licenseFile',
        'licenseReviewStatus', 'redistributionStatus',
        'proprietaryComponentsUnresolved', 'evidenceNotes'
    )

    foreach ($component in $components) {
        $componentId = [string](Get-AndroidDesktopLiteInventoryProperty $component 'id')
        if ([string]::IsNullOrWhiteSpace($componentId)) {
            $componentId = '<missing id>'
        }

        foreach ($propertyName in $requiredProperties) {
            $value = Get-AndroidDesktopLiteInventoryProperty $component $propertyName
            if ($null -eq $value -or ($value -is [string] -and [string]::IsNullOrWhiteSpace($value))) {
                $errors.Add("$componentId is missing required field '$propertyName'.")
            }
        }

        $idValue = Get-AndroidDesktopLiteInventoryProperty $component 'id'
        if ($idValue -is [string] -and -not [string]::IsNullOrWhiteSpace($idValue) -and -not $seenIds.Add([string]$idValue)) {
            $errors.Add("$componentId has a duplicate id.")
        }

        foreach ($urlField in @('sourceUrl', 'licenseFile')) {
            $urlText = [string](Get-AndroidDesktopLiteInventoryProperty $component $urlField)
            $parsedUri = $null
            if (-not [System.Uri]::TryCreate($urlText, [System.UriKind]::Absolute, [ref]$parsedUri) -or
                $null -eq $parsedUri -or $parsedUri.Scheme -ne 'https') {
                $errors.Add("$componentId field '$urlField' must be an absolute HTTPS URL.")
            }
        }

        $licenseReviewStatus = [string](Get-AndroidDesktopLiteInventoryProperty $component 'licenseReviewStatus')
        $redistributionStatus = [string](Get-AndroidDesktopLiteInventoryProperty $component 'redistributionStatus')
        if ($licenseReviewStatus -notin $licenseStates) {
            $errors.Add("$componentId has unsupported licenseReviewStatus '$licenseReviewStatus'.")
        }
        if ($redistributionStatus -notin $redistributionStates) {
            $errors.Add("$componentId has unsupported redistributionStatus '$redistributionStatus'.")
        }

        $proprietaryUnresolved = Get-AndroidDesktopLiteInventoryProperty $component 'proprietaryComponentsUnresolved'
        if ($redistributionStatus -eq 'approved') {
            if ($licenseReviewStatus -ne 'approved') {
                $errors.Add("$componentId cannot be redistribution-approved before licenseReviewStatus is approved.")
            }
            if ([bool]$proprietaryUnresolved) {
                $errors.Add("$componentId cannot be redistribution-approved while proprietary components are unresolved.")
            }
        }
    }

    return [pscustomobject]@{
        isValid = ($errors.Count -eq 0)
        errors = @($errors.ToArray())
        componentCount = $components.Count
    }
}

Export-ModuleMember -Function Test-AndroidDesktopLiteLicenseInventory