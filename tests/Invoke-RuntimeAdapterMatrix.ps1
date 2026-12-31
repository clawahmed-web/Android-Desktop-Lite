[CmdletBinding()]
param(
    [string[]]$Executables = @('powershell.exe', 'pwsh.exe')
)

$ErrorActionPreference = 'Stop'
if ($Executables.Count -ne 2 -or @($Executables | Where-Object { [string]::IsNullOrWhiteSpace($_) }).Count -gt 0 -or @($Executables | Select-Object -Unique).Count -ne $Executables.Count) {
    throw 'The matrix requires exactly two distinct, non-empty PowerShell executable names.'
}
$testPath = Join-Path $PSScriptRoot 'RuntimeAdapter.Tests.ps1'
if (-not (Test-Path -LiteralPath $testPath -PathType Leaf)) {
    throw 'RuntimeAdapter.Tests.ps1 was not found.'
}

$results = @()
foreach ($name in $Executables) {
    $command = Get-Command -Name $name -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($null -eq $command) {
        $results += [pscustomobject]@{
            executable = $name
            status = 'missing'
            exitCode = $null
        }
        continue
    }

    $exitCode = 1
    try {
        $process = Start-Process -FilePath $command.Source -ArgumentList @('-NoLogo', '-NoProfile', '-File', ('"{0}"' -f $testPath)) -Wait -PassThru -NoNewWindow -ErrorAction Stop
        $exitCode = [int]$process.ExitCode
    }
    catch {
        Write-Error -ErrorAction Continue 'PowerShell test process could not be started.'
        $exitCode = 1
    }

    $results += [pscustomobject]@{
        executable = $name
        status = if ($exitCode -eq 0) { 'passed' } else { 'failed' }
        exitCode = $exitCode
    }
}

$results | Format-Table -AutoSize
$missing = @($results | Where-Object { $_.status -eq 'missing' })
$failed = @($results | Where-Object { $_.status -eq 'failed' })
if ($missing.Count -gt 0 -or $failed.Count -gt 0) {
    exit 1
}
exit 0
