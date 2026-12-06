$ErrorActionPreference = 'Stop'
$modulePath = Join-Path $PSScriptRoot '..\src\ArtifactVerification\ArtifactHash.psm1'
Import-Module $modulePath -Force

function Assert-Equal {
    param([object]$Actual, [object]$Expected, [string]$Message)
    if ($Actual -ne $Expected) { throw "$Message Expected '$Expected'; got '$Actual'." }
}

$tempFile = Join-Path $PSScriptRoot ('.artifact-hash-fixture-' + [guid]::NewGuid().ToString('N') + '.tmp')
try {
    [System.IO.File]::WriteAllText($tempFile, 'android-desktop-lite-fixture', [System.Text.UTF8Encoding]::new($false))
    $expected = (Get-FileHash -LiteralPath $tempFile -Algorithm SHA256).Hash
    $before = [System.IO.File]::ReadAllText($tempFile)

    $match = Get-AndroidDesktopLiteArtifactHashVerification -Path $tempFile -ExpectedSha256 $expected.ToUpperInvariant()
    Assert-Equal $match.status 'Match' 'Correct digest was not accepted.'
    Assert-Equal $match.exitCode 0 'Correct digest exit code is incorrect.'

    $wrong = if ($expected[0] -eq '0') { '1' + $expected.Substring(1) } else { '0' + $expected.Substring(1) }
    $mismatch = Get-AndroidDesktopLiteArtifactHashVerification -Path $tempFile -ExpectedSha256 $wrong
    Assert-Equal $mismatch.status 'Mismatch' 'Incorrect digest was not rejected.'
    Assert-Equal $mismatch.exitCode 1 'Mismatch exit code is incorrect.'

    $missing = Get-AndroidDesktopLiteArtifactHashVerification -Path ($tempFile + '.missing') -ExpectedSha256 $expected
    Assert-Equal $missing.status 'MissingFile' 'Missing file was not reported.'
    Assert-Equal $missing.exitCode 3 'Missing-file exit code is incorrect.'

    $invalid = Get-AndroidDesktopLiteArtifactHashVerification -Path $tempFile -ExpectedSha256 'not-a-digest'
    Assert-Equal $invalid.status 'InvalidDigest' 'Malformed digest was not rejected.'
    Assert-Equal $invalid.exitCode 2 'Invalid-digest exit code is incorrect.'

    $after = [System.IO.File]::ReadAllText($tempFile)
    Assert-Equal $after $before 'Verifier modified the input artifact.'
}
finally {
    if ([System.IO.File]::Exists($tempFile)) {
        Remove-Item -LiteralPath $tempFile -Force
    }
}

Write-Output 'PASS: artifact hash match, mismatch, missing file, invalid digest, and no-modification checks.'