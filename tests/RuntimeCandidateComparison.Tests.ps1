$ErrorActionPreference = 'Stop'
$root = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$comparison = [System.IO.File]::ReadAllText((Join-Path $root 'docs\decisions\runtime-comparison.md'))
$required = @('Reviewed:** 2027-01-02','Qualitative scorecard','No total is calculated','Google Android Emulator','Bliss OS','Android-x86','QEMU','EasyDroid crosvm + WHPX research candidate','Windows x64 host','Android guest','Acceleration','Maintenance/security','License/distribution','No runtime or guest image is selected','No candidate is approved for redistribution','proof of concept remains NOT RUN','https://github.com/Windy-Studio-Dev/EasyDroid','https://github.com/Windy-Studio-Dev/WindyAOSP')
foreach ($item in $required) { if (-not $comparison.Contains($item)) { throw "Runtime comparison missing: $item" } }
if (-not $comparison.Contains('EasyDroid is a Windows desktop emulator project using crosvm/WHPX')) { throw 'EasyDroid research evidence is missing.' }
if (-not $comparison.Contains('QEMU is a backend, not a guest.')) { throw 'QEMU must remain identified as a backend, not an Android guest.' }
if ($comparison -match '(?im)^\s*(Selected candidate|Approved candidate)\s*:') { throw 'No candidate may be marked selected or approved.' }
$inventory = Get-Content -LiteralPath (Join-Path $root 'runtime-components.json') -Raw | ConvertFrom-Json
if ($inventory.components.Count -ne 5) { throw 'Expected five inventoried components.' }
$easy = @($inventory.components | Where-Object { $_.id -eq 'easydroid-crosvm-whpx-research' })
if ($easy.Count -ne 1 -or $easy[0].licenseReviewStatus -ne 'unreviewed' -or $easy[0].redistributionStatus -ne 'not-evaluated') { throw 'EasyDroid must remain unapproved.' }
if (@($inventory.components | Where-Object { $_.licenseReviewStatus -eq 'approved' -or $_.redistributionStatus -eq 'approved' }).Count -ne 0) { throw 'No runtime candidate may be approved by research.' }
Write-Output 'PASS: five candidates are aligned; EasyDroid remains unapproved.'
$publishedDigest = 'D3A131488BA5F81E9581B9060D8CDEE7690D9C5F6E517D35739A1E74C5C23CA0'
if (-not $comparison.Contains($publishedDigest)) { throw 'The upstream installer digest must be recorded exactly.' }
if ($publishedDigest -notmatch '\A[0-9A-F]{64}\z') { throw 'The upstream installer digest must be a 64-character uppercase SHA-256 value.' }
if (-not $comparison.Contains('digest was not independently recomputed')) { throw 'The upstream digest must not be represented as locally verified.' }
if (-not $comparison.Contains('installer was not downloaded')) { throw 'The installer acquisition boundary must remain explicit.' }
Write-Output 'PASS: upstream release digest is recorded as unverified metadata; no installer acquisition is claimed.'

