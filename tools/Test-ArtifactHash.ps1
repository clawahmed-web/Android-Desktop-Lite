[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Path,
    [Parameter(Mandatory)]
    [string]$ExpectedSha256
)

$modulePath = Join-Path $PSScriptRoot '..\src\ArtifactVerification\ArtifactHash.psm1'
Import-Module $modulePath -Force
$result = Get-AndroidDesktopLiteArtifactHashVerification -Path $Path -ExpectedSha256 $ExpectedSha256
$result | ConvertTo-Json -Compress
exit $result.exitCode