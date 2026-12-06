$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\RuntimeDiagnostics\RuntimeDiagnostics.psm1'
$contractPath = Join-Path $PSScriptRoot '..\docs\decisions\runtime-diagnostic-codes.md'
$moduleText = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($modulePath))
$contract = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($contractPath))
foreach ($requiredText in @('INVALID_DIAGNOSTIC_INPUT', 'UNKNOWN_STARTUP_FAILURE', 'nextAction', 'raw exception', 'No process')) {
    if (-not $contract.Contains($requiredText)) { throw "Runtime diagnostic contract is missing: $requiredText" }
}
if ($moduleText -match '(?i)Start-Process|ProcessStartInfo|System\.Diagnostics\.Process|Invoke-WebRequest|Invoke-RestMethod|HttpClient|WebClient|TcpClient|UdpClient|System\.Net\.Sockets') {
    throw 'Patch 017 must map diagnostic data only and must not launch a process or use network APIs.'
}

Import-Module $modulePath -Force
function New-DiagnosticRequest([string]$FailureCode) {
    return [pscustomobject]@{ schemaVersion = 1; failureCode = $FailureCode }
}
function Assert-KnownDiagnostic([string]$FailureCode, [string]$ExpectedCode) {
    $result = Resolve-AndroidDesktopLiteStartupDiagnostic -Request (New-DiagnosticRequest $FailureCode)
    if (-not $result.success -or -not $result.knownCode -or $result.code -ne $ExpectedCode -or
        [string]::IsNullOrWhiteSpace($result.message) -or [string]::IsNullOrWhiteSpace($result.nextAction)) {
        throw "Diagnostic mapping failed for $FailureCode."
    }
    return $result
}

$notSelected = Assert-KnownDiagnostic 'RUNTIME_NOT_SELECTED' 'RUNTIME_NOT_SELECTED'
if ($notSelected.message -notmatch 'approved runtime' -or $notSelected.nextAction -notmatch 'license') {
    throw 'Runtime selection diagnostic lacks an actionable license/source next step.'
}
foreach ($failureCode in @('INVALID_RUNTIME_ROOT', 'INVALID_EXECUTABLE_PATH', 'INVALID_GUEST_IMAGE_ROOT', 'INVALID_GUEST_IMAGE_PATH', 'INVALID_WORKING_DIRECTORY')) {
    $null = Assert-KnownDiagnostic $failureCode 'INVALID_RUNTIME_CONFIGURATION'
}
foreach ($failureCode in @('EXECUTABLE_OUTSIDE_RUNTIME_ROOT', 'WORKING_DIRECTORY_OUTSIDE_RUNTIME_ROOT', 'GUEST_IMAGE_OUTSIDE_SELECTED_ROOT', 'PATH_NOT_LOCAL', 'PATH_TRAVERSAL', 'REPARSE_POINT_NOT_ALLOWED')) {
    $null = Assert-KnownDiagnostic $failureCode 'UNSAFE_PATH'
}
foreach ($failureCode in @('UNSUPPORTED_ARGUMENT', 'INVALID_ARGUMENT_ALLOWLIST')) {
    $null = Assert-KnownDiagnostic $failureCode 'UNSUPPORTED_ARGUMENT'
}
$null = Assert-KnownDiagnostic 'PERMISSION_DENIED' 'ACCESS_DENIED'
$null = Assert-KnownDiagnostic 'RESOURCE_UNAVAILABLE' 'RESOURCE_UNAVAILABLE'
foreach ($failureCode in @('ADAPTER_FAILURE', 'INVALID_ADAPTER_RESPONSE', 'SIMULATED_START_FAILURE')) {
    $null = Assert-KnownDiagnostic $failureCode 'START_FAILED'
}

$timeout = Assert-KnownDiagnostic 'OBSERVATION_TIMEOUT' 'START_TIMEOUT'
if ($timeout.nextAction -notmatch 'stopped before retrying') {
    throw 'Timeout recovery guidance must call for checking the selected instance before a retry.'
}

$unknown = Resolve-AndroidDesktopLiteStartupDiagnostic -Request (New-DiagnosticRequest 'FUTURE_PRIVATE_CODE')
if (-not $unknown.success -or $unknown.knownCode -or $unknown.code -ne 'UNKNOWN_STARTUP_FAILURE' -or
    ($unknown | ConvertTo-Json -Compress) -match 'FUTURE_PRIVATE_CODE') {
    throw 'Unknown codes must produce a generic result without echoing the input.'
}
$badSchema = New-DiagnosticRequest 'ADAPTER_FAILURE'
$badSchema.schemaVersion = 2
if ((Resolve-AndroidDesktopLiteStartupDiagnostic -Request $badSchema).code -ne 'INVALID_DIAGNOSTIC_INPUT') {
    throw 'Unsupported diagnostic schemas must fail safely.'
}
$malformed = New-DiagnosticRequest 'C:\Users\secret\runtime.exe'
$malformedResult = Resolve-AndroidDesktopLiteStartupDiagnostic -Request $malformed
if ($malformedResult.code -ne 'INVALID_DIAGNOSTIC_INPUT' -or ($malformedResult | ConvertTo-Json -Compress) -match 'secret|runtime\.exe') {
    throw 'Malformed or path-like codes must not be echoed.'
}
$sensitive = New-DiagnosticRequest 'ADAPTER_FAILURE'
$sensitive | Add-Member -NotePropertyName exceptionMessage -NotePropertyValue 'secret-token C:\Users\private\runtime.exe'
$sensitiveResult = Resolve-AndroidDesktopLiteStartupDiagnostic -Request $sensitive
if ($sensitiveResult.code -ne 'INVALID_DIAGNOSTIC_INPUT' -or
    ($sensitiveResult | ConvertTo-Json -Compress) -match 'secret-token|private|runtime\.exe') {
    throw 'Unexpected exception/path data must not appear in diagnostics.'
}
if ((Resolve-AndroidDesktopLiteStartupDiagnostic -Request $null).code -ne 'INVALID_DIAGNOSTIC_INPUT') {
    throw 'A missing diagnostic request must fail safely.'
}

Write-Output 'PASS: known and unknown startup mappings, actionable guidance, malformed/sensitive input redaction, and no process/network APIs.'

