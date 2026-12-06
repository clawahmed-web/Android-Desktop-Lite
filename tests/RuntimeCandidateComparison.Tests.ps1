$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$path = Join-Path $root 'docs\decisions\runtime-comparison.md'
$comparison = [System.IO.File]::ReadAllText($path)
$required = @(
    'Reviewed:** 2026-12-06',
    'Qualitative scorecard',
    'No total is calculated',
    'Google Android Emulator and SDK system image',
    'Bliss OS FOSS or Vanilla x86_64 guest',
    'Android-x86',
    'QEMU',
    'Windows x64 support',
    'Android guest availability',
    'Acceleration and graphics',
    'Maintenance and security evidence',
    'License and distribution',
    'UNKNOWN',
    'No runtime or guest image is selected',
    'No candidate is approved for redistribution',
    'proof of concept remains NOT RUN',
    'https://developer.android.com/',
    'https://blissos.org/',
    'https://docs.blissos.org/',
    'https://www.android-x86.org/',
    'https://www.qemu.org/'
)
foreach ($item in $required) {
    if (-not $comparison.Contains($item)) {
        throw "Runtime comparison is missing required evidence or guardrail: $item"
    }
}
if ($comparison -notmatch '(?m)^\| QEMU \|[^\r\n]*QEMU does not include an Android guest image') {
    throw 'QEMU must be identified as a backend that needs a separate Android guest.'
}
if ($comparison -match '(?im)^\s*(Selected candidate|Approved candidate)\s*:') {
    throw 'Comparison must not label a candidate selected or approved.'
}
$inventory = Get-Content -LiteralPath (Join-Path $root 'runtime-components.json') -Raw | ConvertFrom-Json
if ($inventory.components.Count -ne 4) {
    throw 'Comparison must remain aligned with all four inventoried components.'
}
if (@($inventory.components | Where-Object { $_.licenseReviewStatus -eq 'approved' -or $_.redistributionStatus -eq 'approved' }).Count -ne 0) {
    throw 'Research must not approve a candidate license or redistribution status.'
}
Write-Output 'PASS: runtime candidate scorecard covers all candidates, dimensions, official evidence, unknowns, and decision gates.'
