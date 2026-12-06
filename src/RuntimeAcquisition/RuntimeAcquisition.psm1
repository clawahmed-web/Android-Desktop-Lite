Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot '..\RuntimeManifest\RuntimeManifest.psm1') -Force
Import-Module (Join-Path $PSScriptRoot '..\LicenseInventory\LicenseInventory.psm1') -Force

function Get-AndroidDesktopLiteAcquisitionProperty {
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
    if ($property.Value -is [array]) { return ,$property.Value }
    return $property.Value
}

function New-AndroidDesktopLiteAcquisitionResult {
    param(
        [Parameter(Mandatory)][string]$Operation,
        [Parameter(Mandatory)][string]$Code,
        [Parameter(Mandatory)][string]$State,
        [bool]$Success = $false,
        [bool]$CallbackInvoked = $false,
        [object]$Review = $null
    )
    return [pscustomobject]@{
        schemaVersion = 1
        operation = $Operation
        success = $Success
        code = $Code
        state = $State
        simulationOnly = $true
        callbackInvoked = $CallbackInvoked
        review = $Review
    }
}

function New-AndroidDesktopLiteAcquisitionReview {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string]$ComponentId,
        [Parameter(Mandatory)][object]$Manifest,
        [Parameter(Mandatory)][object]$LicenseInventory
    )

    if ([string]::IsNullOrWhiteSpace($ComponentId) -or $ComponentId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'INVALID_SELECTION' -State 'blocked'
    }
    $manifestResult = Test-AndroidDesktopLiteRuntimeManifest -Manifest $Manifest
    if (-not $manifestResult.isValid) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'INVALID_MANIFEST' -State 'blocked'
    }
    $inventoryResult = Test-AndroidDesktopLiteLicenseInventory -Inventory $LicenseInventory
    if (-not $inventoryResult.isValid) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'INVALID_LICENSE_INVENTORY' -State 'blocked'
    }

    $manifestId = [string](Get-AndroidDesktopLiteAcquisitionProperty $Manifest 'manifestId')
    $manifestComponents = @((Get-AndroidDesktopLiteAcquisitionProperty $Manifest 'components'))
    $componentMap = @{}
    foreach ($component in $manifestComponents) {
        $componentMap[[string](Get-AndroidDesktopLiteAcquisitionProperty $component 'id')] = $component
    }
    if (-not $componentMap.ContainsKey($ComponentId)) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'UNKNOWN_GUEST' -State 'blocked'
    }
    $selectedGuest = $componentMap[$ComponentId]
    if ([string](Get-AndroidDesktopLiteAcquisitionProperty $selectedGuest 'componentType') -ne 'guest') {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'GUEST_SELECTION_REQUIRED' -State 'blocked'
    }
    if ([bool](Get-AndroidDesktopLiteAcquisitionProperty $selectedGuest 'exampleOnly')) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'EXAMPLE_ONLY' -State 'blocked'
    }

    $inventoryMap = @{}
    foreach ($item in @((Get-AndroidDesktopLiteAcquisitionProperty $LicenseInventory 'components'))) {
        $inventoryMap[[string](Get-AndroidDesktopLiteAcquisitionProperty $item 'id')] = $item
    }

    $queue = [System.Collections.Generic.Queue[string]]::new()
    $queue.Enqueue($ComponentId)
    $visited = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $selectedRecords = [System.Collections.Generic.List[object]]::new()
    while ($queue.Count -gt 0) {
        $currentId = $queue.Dequeue()
        if (-not $visited.Add($currentId)) { continue }
        if (-not $componentMap.ContainsKey($currentId)) {
            return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'INVALID_DEPENDENCY' -State 'blocked'
        }
        $component = $componentMap[$currentId]
        $inventoryItem = $inventoryMap[$currentId]
        if ($null -eq $inventoryItem) {
            return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'LICENSE_INVENTORY_ENTRY_MISSING' -State 'blocked'
        }
        if ([bool](Get-AndroidDesktopLiteAcquisitionProperty $component 'exampleOnly')) {
            return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'EXAMPLE_ONLY' -State 'blocked'
        }
        $componentLicenseId = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'licenseId')
        $componentLicenseUrl = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'licenseUrl')
        $inventoryLicenseId = [string](Get-AndroidDesktopLiteAcquisitionProperty $inventoryItem 'licenseId')
        $inventoryLicenseUrl = [string](Get-AndroidDesktopLiteAcquisitionProperty $inventoryItem 'licenseFile')
        if ($componentLicenseId -cne $inventoryLicenseId -or $componentLicenseUrl -cne $inventoryLicenseUrl) {
            return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code 'LICENSE_REFERENCE_MISMATCH' -State 'blocked'
        }

        $selectedRecords.Add([pscustomobject]@{
            componentId = $currentId
            componentType = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'componentType')
            name = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'name')
            version = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'version')
            architecture = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'architecture')
            sourceUrl = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'sourceUrl')
            downloadUrl = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'downloadUrl')
            expectedSha256 = [string](Get-AndroidDesktopLiteAcquisitionProperty $component 'sha256')
            licenseId = $componentLicenseId
            licenseUrl = $componentLicenseUrl
            licenseReviewStatus = [string](Get-AndroidDesktopLiteAcquisitionProperty $inventoryItem 'licenseReviewStatus')
            redistributionStatus = [string](Get-AndroidDesktopLiteAcquisitionProperty $inventoryItem 'redistributionStatus')
            proprietaryComponentsUnresolved = [bool](Get-AndroidDesktopLiteAcquisitionProperty $inventoryItem 'proprietaryComponentsUnresolved')
        })
        $dependencies = Get-AndroidDesktopLiteAcquisitionProperty $component 'requiresComponentIds'
        foreach ($dependency in @($dependencies)) {
            if (-not [string]::IsNullOrWhiteSpace([string]$dependency)) { $queue.Enqueue([string]$dependency) }
        }
    }

    $canProceed = $true
    foreach ($record in $selectedRecords) {
        if ($record.redistributionStatus -notin @('evaluation-only', 'approved') -or
            $record.licenseReviewStatus -notin @('in-progress', 'approved')) {
            $canProceed = $false
        }
    }
    $review = [pscustomobject]@{
        schemaVersion = 1
        reviewId = [guid]::NewGuid().ToString('N')
        manifestId = $manifestId
        selectedGuestId = $ComponentId
        selectedComponentIds = @($selectedRecords | ForEach-Object { $_.componentId })
        components = $selectedRecords.ToArray()
        canProceedToConfirmation = $canProceed
        confirmationRequired = $true
        confirmed = $false
        simulationOnly = $true
    }
    $code = if ($canProceed) { 'REVIEW_READY' } else { 'LICENSE_REVIEW_REQUIRED' }
    $state = if ($canProceed) { 'awaiting_confirmation' } else { 'blocked' }
    return New-AndroidDesktopLiteAcquisitionResult -Operation 'review' -Code $code -State $state -Success $true -Review $review
}

function Invoke-AndroidDesktopLiteAcquisitionGate {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][object]$Review,
        [Parameter(Mandatory)][bool]$UserConfirmed,
        [Parameter()][scriptblock]$SimulationTransferCallback
    )
    if ($null -eq $Review -or
        [int](Get-AndroidDesktopLiteAcquisitionProperty $Review 'schemaVersion') -ne 1 -or
        [string]::IsNullOrWhiteSpace([string](Get-AndroidDesktopLiteAcquisitionProperty $Review 'reviewId')) -or
        -not [bool](Get-AndroidDesktopLiteAcquisitionProperty $Review 'simulationOnly') -or
        -not [bool](Get-AndroidDesktopLiteAcquisitionProperty $Review 'confirmationRequired') -or
        [bool](Get-AndroidDesktopLiteAcquisitionProperty $Review 'confirmed') -or
        [string]::IsNullOrWhiteSpace([string](Get-AndroidDesktopLiteAcquisitionProperty $Review 'selectedGuestId'))) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'confirm' -Code 'REVIEW_REQUIRED' -State 'blocked'
    }
    if (-not [bool](Get-AndroidDesktopLiteAcquisitionProperty $Review 'canProceedToConfirmation')) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'confirm' -Code 'LICENSE_REVIEW_REQUIRED' -State 'blocked' -Review $Review
    }
    if (-not $UserConfirmed) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'confirm' -Code 'CONFIRMATION_REQUIRED' -State 'awaiting_confirmation' -Review $Review
    }
    if ($null -eq $SimulationTransferCallback) {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'confirm' -Code 'TRANSFER_PROVIDER_UNAVAILABLE' -State 'confirmed_no_transfer' -Review $Review
    }
    try {
        $null = & $SimulationTransferCallback $Review
    }
    catch {
        return New-AndroidDesktopLiteAcquisitionResult -Operation 'confirm' -Code 'SIMULATION_FAILED' -State 'failed' -CallbackInvoked $true -Review $Review
    }
    return New-AndroidDesktopLiteAcquisitionResult -Operation 'confirm' -Code 'SIMULATION_COMPLETED' -State 'simulated' -Success $true -CallbackInvoked $true -Review $Review
}

Export-ModuleMember -Function @(
    'New-AndroidDesktopLiteAcquisitionReview',
    'Invoke-AndroidDesktopLiteAcquisitionGate'
)

