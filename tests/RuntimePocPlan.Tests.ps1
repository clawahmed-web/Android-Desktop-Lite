$ErrorActionPreference = 'Stop'
$planPath = Join-Path $PSScriptRoot 'runtime-poc\README.md'
$templatePath = Join-Path $PSScriptRoot 'runtime-poc\results\TEMPLATE.md'
$plan = [System.IO.File]::ReadAllText($planPath)
$template = [System.IO.File]::ReadAllText($templatePath)

$requiredPlanContent = @(
    'Official Android Emulator reference',
    'Bliss OS FOSS or Vanilla guest',
    'Android-x86 comparison guest',
    'QEMU backend',
    'Hypervisor Platform',
    'checksum',
    'boot-ready state',
    'orientation',
    'Stop conditions',
    'user''s behalf',
    'NOT RUN'
)
foreach ($requiredText in $requiredPlanContent) {
    if (-not $plan.Contains($requiredText)) {
        throw "Runtime POC plan is missing required content: $requiredText"
    }
}

if ($plan -notmatch '(?i)persist') {
    throw 'Runtime POC plan must include a guest-data persistence check.'
}

$requiredTemplateContent = @(
    'Candidate and provenance',
    'Windows Hypervisor Platform',
    'Guest boot-ready state',
    'Data persistence',
    'NOT SELECTED'
)
foreach ($requiredText in $requiredTemplateContent) {
    if (-not $template.Contains($requiredText)) {
        throw "Runtime result template is missing required content: $requiredText"
    }
}

if ($plan -match 'sdkmanager\s+--licenses') {
    throw 'Plan must not automate acceptance of SDK terms.'
}

$lifecyclePath = Join-Path $PSScriptRoot 'runtime-poc\START_STOP.md'
$lifecycle = [System.IO.File]::ReadAllText($lifecyclePath)
if (-not $plan.Contains('](START_STOP.md)')) {
    throw 'Runtime POC plan must link to the live start and stop procedure.'
}
foreach ($scenario in @('Start and ready', 'Graceful stop', 'Readiness timeout', 'Cleanup and host comparison')) {
    if (-not $lifecycle.Contains("| $scenario |")) {
        throw "Lifecycle procedure is missing scenario: $scenario"
    }
}
foreach ($check in @('Target instance reports Android ready', 'Documented graceful shutdown', 'Readiness timeout and recovery', 'Owned process and helper cleanup', 'Windows boot configuration comparison')) {
    if (-not $template.Contains("| $check | NOT RUN |")) {
        throw "Lifecycle results template is missing an untested check: $check"
    }
}

Write-Output 'PASS: runtime POC procedures and templates include the lifecycle acceptance checks.'
