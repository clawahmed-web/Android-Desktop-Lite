Set-StrictMode -Version Latest

function Get-AndroidDesktopLiteEvidenceValue {
    param([Parameter(Mandatory)][AllowNull()][object]$InputObject,[Parameter(Mandatory)][string]$Name)
    if ($null -eq $InputObject) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) {
        if ($InputObject.Contains($Name)) { return $InputObject[$Name] }
        return $null
    }
    $property = $InputObject.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    return $property.Value
}

function Test-AndroidDesktopLiteRuntimeSelectionEvidence {
    [CmdletBinding()]
    param([Parameter(Mandatory)][AllowNull()][object]$Evidence)

    $errors = [System.Collections.Generic.List[string]]::new()
    if ($null -eq $Evidence -or
        ($Evidence -isnot [System.Collections.IDictionary] -and $Evidence -isnot [pscustomobject])) {
        return [pscustomobject]@{ isReady = $false; errors = @('Evidence must be an object.'); mayStartRuntime = $false }
    }

    $required = @(
        'guestId','guestVersion','guestSha256','guestSourceUrl','guestLicenseReview',
        'guestRedistributionReview','backendId','backendVersion','backendSha256','backendSourceUrl',
        'backendLicenseReview','backendRedistributionReview','hypervisorVerified',
        'graphicsVerified','performanceBaselineCaptured','userApproved'
    )
    foreach ($name in $required) {
        if ($null -eq (Get-AndroidDesktopLiteEvidenceValue $Evidence $name)) {
            $errors.Add("Missing evidence field: $name")
        }
    }

    $guestId = Get-AndroidDesktopLiteEvidenceValue $Evidence 'guestId'
    $backendId = Get-AndroidDesktopLiteEvidenceValue $Evidence 'backendId'
    if ($guestId -isnot [string] -or $guestId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        $errors.Add('Guest identifier is not a stable lowercase ID.')
    }
    if ($backendId -isnot [string] -or $backendId -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
        $errors.Add('Backend identifier is not a stable lowercase ID.')
    }
    if ($guestId -is [string] -and $backendId -is [string] -and $guestId -eq $backendId) {
        $errors.Add('Guest and backend must be distinct components.')
    }

    foreach ($name in @('guestVersion','backendVersion')) {
        $value = Get-AndroidDesktopLiteEvidenceValue $Evidence $name
        if ($value -isnot [string] -or [string]::IsNullOrWhiteSpace($value) -or
            $value -match '^(?i:latest|unknown|not pinned)$') {
            $errors.Add("$name must be an exact pinned version.")
        }
    }
    foreach ($name in @('guestSha256','backendSha256')) {
        $value = Get-AndroidDesktopLiteEvidenceValue $Evidence $name
        if ($value -isnot [string] -or $value -notmatch '^[A-Fa-f0-9]{64}$' -or $value -match '^0{64}$') {
            $errors.Add("$name must be a non-placeholder SHA-256 digest.")
        }
    }
    foreach ($name in @('guestSourceUrl','backendSourceUrl')) {
        $value = Get-AndroidDesktopLiteEvidenceValue $Evidence $name
        $uri = $null
        if ($value -isnot [string] -or
            -not [System.Uri]::TryCreate($value,[System.UriKind]::Absolute,[ref]$uri) -or
            $null -eq $uri -or $uri.Scheme -ne 'https' -or
            [string]::IsNullOrWhiteSpace($uri.Host) -or
            -not [string]::IsNullOrEmpty($uri.UserInfo) -or
            -not [string]::IsNullOrEmpty($uri.Fragment)) {
            $errors.Add("$name must be an absolute HTTPS source.")
        }
    }
    foreach ($name in @('guestLicenseReview','guestRedistributionReview',
                         'backendLicenseReview','backendRedistributionReview')) {
        if ((Get-AndroidDesktopLiteEvidenceValue $Evidence $name) -ne 'approved') {
            $errors.Add("$name must be explicitly approved.")
        }
    }
    foreach ($name in @('hypervisorVerified','graphicsVerified','performanceBaselineCaptured','userApproved')) {
        if ((Get-AndroidDesktopLiteEvidenceValue $Evidence $name) -isnot [bool] -or
            -not (Get-AndroidDesktopLiteEvidenceValue $Evidence $name)) {
            $errors.Add("$name must be true before runtime selection.")
        }
    }

    $ready = $errors.Count -eq 0
    return [pscustomobject]@{
        isReady = $ready
        errors = $errors.ToArray()
        mayStartRuntime = $false
    }
}

Export-ModuleMember -Function Test-AndroidDesktopLiteRuntimeSelectionEvidence
