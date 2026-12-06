$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$decision = Get-Content -LiteralPath (Join-Path $root 'docs/decisions/runtime-selection.md') -Raw
$inventory = Get-Content -LiteralPath (Join-Path $root 'runtime-components.json') -Raw | ConvertFrom-Json

foreach ($record in @(
    '**Decision:** DEFERRED',
    '**Production adapter:** BLOCKED (Patch 021)',
    '**Selected guest and backend:** None',
    '**Live guest evidence:** NOT RUN (Patch 018)',
    '**Target-host performance:** NOT RUN.',
    '## Evidence required to reopen'
)) {
    if (-not $decision.Contains($record)) { throw "Missing decision record: $record" }
}

$rows = @([regex]::Matches($decision, '(?m)^\| `([a-z0-9-]+)` \| DEFERRED \| ([^|\r\n]+) \|\r?$'))
$listedIds = @($rows | ForEach-Object {
    if ([string]::IsNullOrWhiteSpace($_.Groups[2].Value)) {
        throw 'Each deferred candidate requires a blocking reason.'
    }
    $_.Groups[1].Value
})
$inventoryIds = @($inventory.components | ForEach-Object { $_.id })
if ($listedIds.Count -ne $inventoryIds.Count -or (Compare-Object ($listedIds | Sort-Object) ($inventoryIds | Sort-Object))) {
    throw 'The decision must cover every inventory entry exactly once.'
}
foreach ($component in $inventory.components) {
    if ($component.licenseReviewStatus -ne 'unreviewed' -or $component.redistributionStatus -ne 'not-evaluated') {
        throw 'Inventory review changed. Revisit the recorded selection decision.'
    }
}

foreach ($path in @(
    '../../tests/runtime-poc/START_STOP.md',
    '../../tests/runtime-poc/README.md',
    'runtime-performance-baseline.md',
    'runtime-adapter-contract.md'
)) {
    if (-not $decision.Contains("]($path)") -or
        -not (Test-Path -LiteralPath (Join-Path (Join-Path $root 'docs/decisions') $path) -PathType Leaf)) {
        throw "Missing integration prerequisite: $path"
    }
}

Write-Output 'PASS: deferred decision covers current runtime candidates and links the evidence required before integration.'
