[CmdletBinding()]
param(
    [ValidateNotNull()]
    [double[]] $ColdBootMilliseconds = @(),
    [ValidateNotNull()]
    [double[]] $WarmBootMilliseconds = @(),
    [double] $IdleCpuMilliseconds,
    [double] $IdleElapsedMilliseconds,
    [int] $LogicalProcessorCount,
    [ValidateNotNull()]
    [double[]] $IdleWorkingSetMiB = @(),
    [ValidateNotNull()]
    [double[]] $FrameIntervalMilliseconds = @()
)

$ErrorActionPreference = 'Stop'

function Assert-BaselineSamples {
    param([double[]] $Samples, [string] $Name, [switch] $AllowZero)

    foreach ($sample in $Samples) {
        if ([double]::IsNaN($sample) -or [double]::IsInfinity($sample) -or
            $sample -lt 0 -or ($sample -eq 0 -and -not $AllowZero)) {
            throw "$Name contains an invalid sample."
        }
    }
}

function Get-BaselineMedian {
    param([double[]] $SortedSamples)

    $middle = [int][Math]::Floor($SortedSamples.Count / 2)
    if ($SortedSamples.Count % 2 -eq 1) {
        return $SortedSamples[$middle]
    }
    return ($SortedSamples[$middle - 1] / 2) + ($SortedSamples[$middle] / 2)
}

function Get-BootSummary {
    param([double[]] $Samples, [string] $Name)

    Assert-BaselineSamples -Samples $Samples -Name $Name
    if ($Samples.Count -gt 3) {
        throw "$Name permits up to three successful attempts."
    }
    $median = $null
    if ($Samples.Count -eq 3) {
        $median = Get-BaselineMedian -SortedSamples @($Samples | Sort-Object)
    }
    return [pscustomobject]@{
        successfulSamples = $Samples.Count
        medianMilliseconds = $median
    }
}

$coldBoot = Get-BootSummary -Samples $ColdBootMilliseconds -Name 'Cold boot'
$warmBoot = Get-BootSummary -Samples $WarmBootMilliseconds -Name 'Warm boot'
$idle = $null
$idleInputs = @('IdleCpuMilliseconds', 'IdleElapsedMilliseconds', 'LogicalProcessorCount', 'IdleWorkingSetMiB')
$providedIdleInputs = @($idleInputs | Where-Object { $PSBoundParameters.ContainsKey($_) })
if ($providedIdleInputs.Count -gt 0) {
    if ($providedIdleInputs.Count -ne $idleInputs.Count -or $IdleWorkingSetMiB.Count -ne 60) {
        throw 'Idle measurement requires CPU time, elapsed time, logical processors, and exactly 60 memory samples.'
    }
    Assert-BaselineSamples -Samples @($IdleCpuMilliseconds) -Name 'Idle CPU' -AllowZero
    Assert-BaselineSamples -Samples @($IdleElapsedMilliseconds) -Name 'Idle elapsed time'
    Assert-BaselineSamples -Samples $IdleWorkingSetMiB -Name 'Idle memory' -AllowZero
    if ($IdleElapsedMilliseconds -lt 59000 -or $IdleElapsedMilliseconds -gt 61000 -or $LogicalProcessorCount -lt 1) {
        throw 'Idle measurement requires 59 to 61 seconds and a positive logical processor count.'
    }
    $availableCpuTime = $IdleElapsedMilliseconds * $LogicalProcessorCount
    if ($IdleCpuMilliseconds -gt $availableCpuTime) {
        throw 'Idle CPU time exceeds the available host CPU time.'
    }
    $memory = @($IdleWorkingSetMiB | Sort-Object)
    $idle = [pscustomobject]@{
        cpuPercent = ($IdleCpuMilliseconds / $availableCpuTime) * 100
        memorySamples = $memory.Count
        medianWorkingSetMiB = Get-BaselineMedian -SortedSamples $memory
        maxObservedWorkingSetMiB = $memory[-1]
    }
}

$frame = $null
if ($FrameIntervalMilliseconds.Count -gt 0) {
    Assert-BaselineSamples -Samples $FrameIntervalMilliseconds -Name 'Frame timing'
    $span = ($FrameIntervalMilliseconds | Measure-Object -Sum).Sum
    if ([double]::IsInfinity($span) -or $span -lt 30000) {
        throw 'Frame timing requires at least 30 seconds of consecutive presentation intervals.'
    }
    $intervals = @($FrameIntervalMilliseconds | Sort-Object)
    $rank = [int][Math]::Ceiling(0.95 * $intervals.Count)
    $frame = [pscustomobject]@{
        intervalSamples = $intervals.Count
        spanMilliseconds = $span
        medianMilliseconds = Get-BaselineMedian -SortedSamples $intervals
        p95Milliseconds = $intervals[$rank - 1]
    }
}

[pscustomobject]@{
    coldBoot = $coldBoot
    warmBoot = $warmBoot
    idle = $idle
    frame = $frame
}
