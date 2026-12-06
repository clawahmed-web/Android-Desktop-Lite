$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeAcquisition\RuntimeAcquisition.psm1'
$manifestModule = Join-Path $PSScriptRoot '..\src\RuntimeManifest\RuntimeManifest.psm1'
Import-Module $modulePath -Force
Import-Module $manifestModule -Force

$inventory = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\runtime-components.json') -Raw | ConvertFrom-Json
$guestInventory = @($inventory.components | Where-Object id -eq 'google-android-emulator-reference')[0]
$backendInventory = @($inventory.components | Where-Object id -eq 'qemu-system-backend')[0]
$manifest = [pscustomobject]@{
    formatVersion = 1
    manifestId = 'offline-selection-fixture'
    components = @(
        [pscustomobject]@{
            id = $guestInventory.id
            name = 'Offline guest selection fixture'
            componentType = 'guest'
            version = 'fixture-1'
            architecture = 'x86_64'
            sourceUrl = 'https://example.org/guest-source'
            downloadUrl = 'https://example.org/guest-artifact'
            sha256 = ('a' * 64)
            licenseId = $guestInventory.licenseId
            licenseUrl = $guestInventory.licenseFile
            exampleOnly = $false
            requiresComponentIds = @($backendInventory.id)
        }
        [pscustomobject]@{
            id = $backendInventory.id
            name = 'Offline backend selection fixture'
            componentType = 'backend'
            version = 'fixture-1'
            architecture = 'x86_64'
            sourceUrl = 'https://example.org/backend-source'
            downloadUrl = 'https://example.org/backend-artifact'
            sha256 = ('b' * 64)
            licenseId = $backendInventory.licenseId
            licenseUrl = $backendInventory.licenseFile
            exampleOnly = $false
        }
    )
}
$transferState = @{ calls = 0 }
$fakeCallback = {
    param($review)
    $transferState.calls++
    return @{ simulated = $true }
}.GetNewClosure()
$throwingCallback = {
    param($review)
    $transferState.calls++
    throw 'synthetic transfer failure'
}.GetNewClosure()
$unchangedPaths = @(
    (Join-Path $PSScriptRoot '..\runtime-components.json'),
    (Join-Path $PSScriptRoot '..\examples\runtime-manifest.example.json')
)
$unchangedHashes = @{}
foreach ($path in $unchangedPaths) {
    $unchangedHashes[$path] = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}

$noSelection = New-AndroidDesktopLiteAcquisitionReview -ComponentId '' -Manifest $manifest -LicenseInventory $inventory
if ($noSelection.success -or $noSelection.code -ne 'INVALID_SELECTION') {
    throw 'The review must require an explicit guest ID; no default candidate is allowed.'
}

$blockedReview = New-AndroidDesktopLiteAcquisitionReview -ComponentId $guestInventory.id -Manifest $manifest -LicenseInventory $inventory
if (-not $blockedReview.success -or $blockedReview.code -ne 'LICENSE_REVIEW_REQUIRED' -or
    $blockedReview.review.components.Count -ne 2 -or
    $blockedReview.review.components[0].licenseReviewStatus -ne 'unreviewed' -or
    $blockedReview.review.components[0].redistributionStatus -ne 'not-evaluated') {
    throw 'The review must show current inventory decisions and include the backend dependency.'
}
$blockedAttempt = Invoke-AndroidDesktopLiteAcquisitionGate -Review $blockedReview.review -UserConfirmed $true -SimulationTransferCallback $fakeCallback
if ($blockedAttempt.code -ne 'LICENSE_REVIEW_REQUIRED' -or $blockedAttempt.callbackInvoked -or $transferState.calls -ne 0) {
    throw 'Unreviewed candidates must not reach the transfer callback.'
}

$evaluationInventory = $inventory | ConvertTo-Json -Depth 20 | ConvertFrom-Json
foreach ($component in @($evaluationInventory.components | Where-Object id -in @($guestInventory.id, $backendInventory.id))) {
    $component.licenseReviewStatus = 'in-progress'
    $component.redistributionStatus = 'evaluation-only'
}
$eligibleReview = New-AndroidDesktopLiteAcquisitionReview -ComponentId $guestInventory.id -Manifest $manifest -LicenseInventory $evaluationInventory
if (-not $eligibleReview.success -or $eligibleReview.code -ne 'REVIEW_READY' -or
    $eligibleReview.review.components[0].expectedSha256 -ne ('a' * 64) -or
    $eligibleReview.review.components[1].componentType -ne 'backend') {
    throw 'The review must display exact provenance for the selected guest and its backend.'
}
$declined = Invoke-AndroidDesktopLiteAcquisitionGate -Review $eligibleReview.review -UserConfirmed $false -SimulationTransferCallback $fakeCallback
if ($declined.code -ne 'CONFIRMATION_REQUIRED' -or $declined.callbackInvoked -or $transferState.calls -ne 0) {
    throw 'Declining confirmation must not invoke the transfer callback.'
}
$confirmed = Invoke-AndroidDesktopLiteAcquisitionGate -Review $eligibleReview.review -UserConfirmed $true
if ($confirmed.code -ne 'TRANSFER_PROVIDER_UNAVAILABLE' -or $confirmed.callbackInvoked -or $transferState.calls -ne 0) {
    throw 'Confirmation without a provider must not transfer anything.'
}
$simulated = Invoke-AndroidDesktopLiteAcquisitionGate -Review $eligibleReview.review -UserConfirmed $true -SimulationTransferCallback $fakeCallback
if (-not $simulated.success -or $simulated.code -ne 'SIMULATION_COMPLETED' -or
    -not $simulated.simulationOnly -or -not $simulated.callbackInvoked -or $transferState.calls -ne 1) {
    throw 'Only explicit selection plus confirmation may reach the test-only simulated callback.'
}
$forgedReview = $eligibleReview.review | ConvertTo-Json -Depth 20 | ConvertFrom-Json
$forgedReview.confirmed = $true
$forgedAttempt = Invoke-AndroidDesktopLiteAcquisitionGate -Review $forgedReview -UserConfirmed $true -SimulationTransferCallback $fakeCallback
if ($forgedAttempt.code -ne 'REVIEW_REQUIRED' -or $forgedAttempt.callbackInvoked -or $transferState.calls -ne 1) {
    throw 'A pre-confirmed or modified review must be rejected without invoking the callback.'
}
$failed = Invoke-AndroidDesktopLiteAcquisitionGate -Review $eligibleReview.review -UserConfirmed $true -SimulationTransferCallback $throwingCallback
if ($failed.code -ne 'SIMULATION_FAILED' -or $failed.state -ne 'failed' -or
    -not $failed.simulationOnly -or -not $failed.callbackInvoked -or $transferState.calls -ne 2) {
    throw 'A simulated transfer failure must be explicit and remain simulation-only.'
}

$badLicenseManifest = $manifest | ConvertTo-Json -Depth 20 | ConvertFrom-Json
$badLicenseManifest.components[0].licenseId = 'Mismatch'
$mismatch = New-AndroidDesktopLiteAcquisitionReview -ComponentId $guestInventory.id -Manifest $badLicenseManifest -LicenseInventory $evaluationInventory
if ($mismatch.code -ne 'LICENSE_REFERENCE_MISMATCH') {
    throw 'Manifest license references must match the reviewed inventory entry.'
}

$example = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\examples\runtime-manifest.example.json') -Raw | ConvertFrom-Json
$exampleResult = New-AndroidDesktopLiteAcquisitionReview -ComponentId 'example-android-guest' -Manifest $example -LicenseInventory $inventory
if ($exampleResult.code -ne 'EXAMPLE_ONLY') {
    throw 'Synthetic manifest examples must never become acquisition candidates.'
}

$moduleText = [System.IO.File]::ReadAllText($modulePath)
if ($moduleText -match '(?i)Invoke-WebRequest|Invoke-RestMethod|Start-BitsTransfer|HttpClient|WebClient|Start-Process') {
    throw 'Patch 012 must not contain a real network, transfer, or process-launch implementation.'
}
foreach ($path in $unchangedPaths) {
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $unchangedHashes[$path]) {
        throw "Acquisition review altered an input file: $path"
    }
}

Write-Output 'PASS: explicit selection, provenance review, inventory gates, confirmation/decline/failure paths, no input-file mutation, and test-only callback.'

