Set-StrictMode -Version Latest

function Test-AndroidDesktopLiteSha256Match {
    param(
        [string]$Expected,
        [string]$Actual
    )

    if ($Expected.Length -ne 64 -or $Actual.Length -ne 64) {
        return $false
    }

    $difference = 0
    for ($index = 0; $index -lt 64; $index++) {
        $difference = $difference -bor (
            ([int][char]$Expected[$index]) -bxor ([int][char]$Actual[$index])
        )
    }
    return ($difference -eq 0)
}

function Get-AndroidDesktopLiteArtifactHashVerification {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path,
        [Parameter(Mandatory)]
        [string]$ExpectedSha256
    )

    if ($ExpectedSha256 -cnotmatch '^[0-9a-fA-F]{64}$') {
        return [pscustomobject]@{
            status = 'InvalidDigest'
            expectedSha256 = $ExpectedSha256
            actualSha256 = $null
            exitCode = 2
            message = 'Expected SHA-256 must contain exactly 64 hexadecimal characters.'
        }
    }

    $absolutePath = [System.IO.Path]::GetFullPath($Path)
    if (-not [System.IO.File]::Exists($absolutePath)) {
        return [pscustomobject]@{
            status = 'MissingFile'
            expectedSha256 = $ExpectedSha256.ToLowerInvariant()
            actualSha256 = $null
            exitCode = 3
            message = 'Artifact file does not exist.'
        }
    }

    try {
        $actual = (Get-FileHash -LiteralPath $absolutePath -Algorithm SHA256 -ErrorAction Stop).Hash
    }
    catch {
        return [pscustomobject]@{
            status = 'ReadError'
            expectedSha256 = $ExpectedSha256.ToLowerInvariant()
            actualSha256 = $null
            exitCode = 4
            message = "Artifact could not be read: $($_.Exception.Message)"
        }
    }

    $matches = Test-AndroidDesktopLiteSha256Match -Expected $ExpectedSha256.ToLowerInvariant() -Actual $actual.ToLowerInvariant()

    if ($matches) {
        return [pscustomobject]@{
            status = 'Match'
            expectedSha256 = $ExpectedSha256.ToLowerInvariant()
            actualSha256 = $actual.ToLowerInvariant()
            exitCode = 0
            message = 'SHA-256 matches.'
        }
    }

    return [pscustomobject]@{
        status = 'Mismatch'
        expectedSha256 = $ExpectedSha256.ToLowerInvariant()
        actualSha256 = $actual.ToLowerInvariant()
        exitCode = 1
        message = 'SHA-256 does not match.'
    }
}

Export-ModuleMember -Function Get-AndroidDesktopLiteArtifactHashVerification