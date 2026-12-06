$ErrorActionPreference = 'Stop'
$decisionPath = Join-Path $PSScriptRoot '..\docs\decisions\storage-layout.md'
$text = Get-Content -LiteralPath $decisionPath -Raw

$required = @(
    '## Data classes and ownership',
    '## Mode mapping',
    '## Path and permission rules',
    '## Low space and interrupted operations',
    '## Removable-drive loss',
    '## Backup and restore boundary',
    '## Patch 013 boundary',
    'RuntimeRoot/runtimes/{runtime-id}/{version}',
    'InstanceRoot/{instance-id}/data',
    'InstanceRoot/{instance-id}/cache',
    'BackupRoot/{instance-id}/{backup-id}',
    '| Installed |',
    '| Portable program |',
    '| Full portable |',
    '%LOCALAPPDATA%\AndroidDesktopLite\runtimes',
    'root identity marker',
    'Do not silently delete cache, user data, or backups',
    'do not start or create a replacement tree elsewhere',
    'require explicit confirmation before replacing an existing instance'
)
foreach ($entry in $required) {
    if (-not $text.Contains($entry)) { throw "Storage layout decision is missing required contract text: $entry" }
}

$rootNames = @('RuntimeRoot', 'InstanceRoot', 'CacheRoot', 'BackupRoot')
foreach ($rootName in $rootNames) {
    if (-not $text.Contains($rootName)) { throw "Storage layout does not define $rootName." }
}
if ([regex]::IsMatch($text, '(?im)\b[A-Z]:\\')) {
    throw 'Storage layout must use resolved roots, not hard-coded Windows drive letters.'
}
if ($text -notmatch '(?i)different physical device.*failure|different physical device is needed') {
    throw 'Storage layout must explain that a same-device backup cannot protect against device loss.'
}

Write-Output 'PASS: storage roots, three modes, permissions, low-space handling, removable-drive loss, and backup/restore boundaries are documented.'

