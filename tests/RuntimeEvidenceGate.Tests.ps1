$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\src\RuntimeEvidence\RuntimeEvidence.psm1') -Force

$valid = @{
    guestId = 'approved-android-guest'; guestVersion = '2026.12.1'
    guestSha256 = ('a' * 64); guestSourceUrl = 'https://vendor.example/guest'
    guestLicenseReview = 'approved'; guestRedistributionReview = 'approved'
    backendId = 'approved-windows-backend'; backendVersion = '4.2.1'
    backendSha256 = ('b' * 64); backendSourceUrl = 'https://vendor.example/backend'
    backendLicenseReview = 'approved'; backendRedistributionReview = 'approved'
    hypervisorVerified = $true; graphicsVerified = $true
    performanceBaselineCaptured = $true; userApproved = $true
}
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $valid
if (-not $result.isReady -or $result.errors.Count -ne 0) { throw 'Complete synthetic evidence should pass.' }
if ($result.mayStartRuntime) { throw 'Evidence validation must never start a runtime.' }

$blocked = $valid.Clone()
$blocked.guestRedistributionReview = 'unreviewed'
$blocked.userApproved = $false
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $blocked
if ($result.isReady -or $result.mayStartRuntime -or $result.errors.Count -lt 2) {
    throw 'Unreviewed redistribution and absent user approval must block selection.'
}

$badHash = $valid.Clone(); $badHash.backendSha256 = ('0' * 64)
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $badHash
if ($result.isReady) { throw 'Placeholder digest must be rejected.' }

$badUrl = $valid.Clone(); $badUrl.guestSourceUrl = 'file:///guest.img'
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $badUrl
if ($result.isReady) { throw 'Non-HTTPS source must be rejected.' }

$missing = $valid.Clone(); $missing.Remove('graphicsVerified')
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $missing
if ($result.isReady) { throw 'Missing host graphics evidence must be rejected.' }

$credentialUrl = $valid.Clone(); $credentialUrl.guestSourceUrl = 'https://user:secret@vendor.example/guest'
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $credentialUrl
if ($result.isReady) { throw 'Credential-bearing provenance URL must be rejected.' }

$fragmentUrl = $valid.Clone(); $fragmentUrl.backendSourceUrl = 'https://vendor.example/backend#unreviewed'
$result = Test-AndroidDesktopLiteRuntimeSelectionEvidence -Evidence $fragmentUrl
if ($result.isReady) { throw 'Fragment-bearing provenance URL must be rejected.' }

Write-Output 'PASS: runtime evidence gate requires pinned guest/backend, SHA-256, HTTPS provenance, separate license and redistribution approvals, host checks and user approval; it never starts a runtime.'
