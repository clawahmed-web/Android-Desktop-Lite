$ErrorActionPreference = 'Stop'
$tool = Join-Path $PSScriptRoot '../tools/Measure-RuntimeBaseline.ps1'
$protocol = Get-Content -LiteralPath (Join-Path $PSScriptRoot '../docs/decisions/runtime-performance-baseline.md') -Raw
$worksheet = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'runtime-poc/results/BASELINE.md') -Raw

function Assert-Equal {
    param($Actual, $Expected, [string] $Label)
    if ($Actual -ne $Expected) {
        throw "$Label expected [$Expected], got [$Actual]."
    }
}

function Assert-Rejected {
    param([scriptblock] $Action, [string] $ExpectedError)
    try {
        & $Action | Out-Null
    } catch {
        if ($_.Exception.Message -notlike "*$ExpectedError*") { throw }
        return
    }
    throw "Expected rejection: $ExpectedError"
}

foreach ($metric in @('Cold boot', 'Warm boot', 'Idle CPU', 'Idle memory', 'Frame timing')) {
    if (-not $protocol.Contains("| $metric |")) { throw "Missing definition: $metric" }
}
Assert-Equal ([regex]::Matches($worksheet, '\| (Cold|Warm) \| [123] \| NOT RUN \|').Count) 6 'Boot attempt slots'

$frameIntervals = @(1..1800 | ForEach-Object { if ($_ -le 1700) { 17 } else { 22 } })
$summary = & $tool -ColdBootMilliseconds @(900, 1100, 1000) -WarmBootMilliseconds @(700, 800, 600) `
    -IdleCpuMilliseconds 9000 -IdleElapsedMilliseconds 60000 -LogicalProcessorCount 3 `
    -IdleWorkingSetMiB @(60..1) -FrameIntervalMilliseconds $frameIntervals
Assert-Equal $summary.coldBoot.medianMilliseconds 1000 'Cold boot median'
Assert-Equal $summary.warmBoot.medianMilliseconds 700 'Warm boot median'
Assert-Equal $summary.idle.cpuPercent 5 'Host-normalized idle CPU percent'
Assert-Equal $summary.idle.memorySamples 60 'Memory sample count'
Assert-Equal $summary.idle.medianWorkingSetMiB 30.5 'Even memory median'
Assert-Equal $summary.idle.maxObservedWorkingSetMiB 60 'Maximum observed memory'
Assert-Equal $summary.frame.intervalSamples 1800 'Frame sample count'
Assert-Equal $summary.frame.spanMilliseconds 31100 'Frame trace span'
Assert-Equal $summary.frame.medianMilliseconds 17 'Frame median'
Assert-Equal $summary.frame.p95Milliseconds 22 'Nearest-rank frame p95'

$partial = & $tool -ColdBootMilliseconds @(100, 200)
Assert-Equal $partial.coldBoot.successfulSamples 2 'Partial boot sample count'
Assert-Equal $partial.coldBoot.medianMilliseconds $null 'Partial boot median'
Assert-Equal $partial.idle $null 'Absent idle measurement'
Assert-Equal $partial.frame $null 'Absent frame measurement'

Assert-Rejected { & $tool -WarmBootMilliseconds @(1, 2, 3, 4) } 'up to three'
Assert-Rejected { & $tool -WarmBootMilliseconds @(0) } 'invalid sample'
Assert-Rejected { & $tool -FrameIntervalMilliseconds @([double]::NaN) } 'invalid sample'
Assert-Rejected { & $tool -FrameIntervalMilliseconds @(16, 17) } 'at least 30 seconds'
Assert-Rejected { & $tool -IdleCpuMilliseconds 0 } 'exactly 60 memory samples'
Assert-Rejected {
    & $tool -IdleCpuMilliseconds 0 -IdleElapsedMilliseconds 58000 -LogicalProcessorCount 1 -IdleWorkingSetMiB @(1..60)
} '59 to 61 seconds'
Assert-Rejected {
    & $tool -IdleCpuMilliseconds 60001 -IdleElapsedMilliseconds 60000 -LogicalProcessorCount 1 -IdleWorkingSetMiB @(1..60)
} 'exceeds the available host CPU time'

Write-Output 'PASS: baseline protocol, calculator and worksheet.'
