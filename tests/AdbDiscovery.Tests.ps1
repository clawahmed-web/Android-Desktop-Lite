$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\AdbDiscovery\AdbDiscovery.psm1'
$contractPath = Join-Path $PSScriptRoot '..\docs\decisions\adb-discovery-policy.md'
$moduleText = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($modulePath))
$contract = [System.IO.File]::ReadAllText([System.IO.Path]::GetFullPath($contractPath))
foreach ($requiredText in @('loopback', 'user-selected', 'queryPerformed', 'networkAccessed', 'No sockets', 'No network scan')) {
    if (-not $contract.Contains($requiredText)) { throw "ADB discovery policy is missing: $requiredText" }
}
if ($moduleText -match '(?i)Start-Process|ProcessStartInfo|System\.Diagnostics\.Process|System\.Net\.Sockets|TcpClient|UdpClient|Invoke-WebRequest|Invoke-RestMethod|HttpClient|WebClient|adb\.exe') {
    throw 'Patch 016 must validate policy only and must not invoke a process, ADB, or a network API.'
}

Import-Module $modulePath -Force
function New-Selection([string]$Endpoint, [bool]$UserSelected = $true) {
    return [pscustomobject]@{ schemaVersion = 1; userSelected = $UserSelected; endpoint = $Endpoint }
}

$ipv4 = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '127.0.0.1:5555')
if (-not $ipv4.success -or $ipv4.code -ne 'OK' -or $ipv4.endpoint -ne '127.0.0.1:5555' -or
    -not $ipv4.userSelected -or $ipv4.queryPerformed -or $ipv4.networkAccessed) {
    throw 'Explicitly selected IPv4 loopback endpoint did not validate without contacting it.'
}
$ipv4Range = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '127.0.0.2:00055')
if (-not $ipv4Range.success -or $ipv4Range.endpoint -ne '127.0.0.2:55') {
    throw 'A numeric IPv4 loopback address or normalized port was not accepted.'
}
$ipv6 = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '[::1]:5555')
if (-not $ipv6.success -or $ipv6.endpoint -ne '[::1]:5555') {
    throw 'Explicitly selected IPv6 loopback endpoint did not validate.'
}

$notSelected = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '127.0.0.1:5555' $false)
if ($notSelected.success -or $notSelected.code -ne 'SELECTION_REQUIRED' -or $notSelected.endpoint) {
    throw 'An endpoint without explicit user selection must be blocked.'
}
$remote = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '192.0.2.10:5555')
if ($remote.success -or $remote.code -ne 'ENDPOINT_NOT_LOOPBACK' -or $remote.endpoint) {
    throw 'A remote or non-loopback endpoint must be rejected without echoing it.'
}
$wildcard = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '0.0.0.0:5555')
if ($wildcard.success -or $wildcard.code -ne 'WILDCARD_ENDPOINT_NOT_ALLOWED') {
    throw 'An IPv4 wildcard endpoint must be rejected.'
}
$wildcard6 = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '[::]:5555')
if ($wildcard6.success -or $wildcard6.code -ne 'WILDCARD_ENDPOINT_NOT_ALLOWED') {
    throw 'An IPv6 wildcard endpoint must be rejected.'
}
$dnsName = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection 'localhost:5555')
if ($dnsName.success -or $dnsName.code -ne 'INVALID_ENDPOINT') {
    throw 'DNS names must be rejected without name resolution.'
}
$unbracketed = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '::1:5555')
if ($unbracketed.success -or $unbracketed.code -ne 'INVALID_ENDPOINT') {
    throw 'Unbracketed IPv6 endpoint syntax must be rejected.'
}
$badPort = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '127.0.0.1:65536')
if ($badPort.success -or $badPort.code -ne 'INVALID_PORT') {
    throw 'Ports outside the TCP port range must be rejected.'
}
$zeroPort = Test-AndroidDesktopLiteAdbEndpointSelection -Selection (New-Selection '127.0.0.1:0')
if ($zeroPort.success -or $zeroPort.code -ne 'INVALID_PORT') {
    throw 'Port zero must be rejected.'
}
$badSchema = New-Selection '127.0.0.1:5555'
$badSchema.schemaVersion = 2
if ((Test-AndroidDesktopLiteAdbEndpointSelection -Selection $badSchema).code -ne 'INVALID_SELECTION') {
    throw 'Unsupported selection schema must be rejected.'
}
$extraField = New-Selection '127.0.0.1:5555'
$extraField | Add-Member -NotePropertyName scanNetwork -NotePropertyValue $true
if ((Test-AndroidDesktopLiteAdbEndpointSelection -Selection $extraField).code -ne 'INVALID_SELECTION') {
    throw 'Unknown selection properties must be rejected.'
}
if ((Test-AndroidDesktopLiteAdbEndpointSelection -Selection $null).code -ne 'INVALID_SELECTION') {
    throw 'A missing selection must be rejected.'
}

Write-Output 'PASS: selected loopback policy, IPv4/IPv6 parsing, wildcard/remote/DNS/port rejection, no network contact, and no process/ADB APIs.'
