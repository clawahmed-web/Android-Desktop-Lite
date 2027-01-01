# Patch 041 — Directory output target failure regression

Branch: `work/patch-041-directory-target-failure-cleanup-20270101`
Base Patch 040: `269cb6d8d789458790d736f01535e500a6801262`

## Change
Extended `tests/HostProbe.Output.Tests.ps1` with an existing directory passed as `-OutputPath`. The output writer must fail rather than claim success, preserve the directory, and clean any sibling `.tmp` or `.bak` files.

## Verification
- Test commit: `071b7e98ef6f3a2d5bf2d28eb2fd8de8d7730b02`.
- Exact Windows PowerShell 5.1 and PowerShell 7 matrix is pending. No local PowerShell interpreter is available in the Linux harness.
- Synthetic host filesystem test only. No Android guest/provider selection, installation or launch. Patch 018 remains NOT RUN.

## Resume
Inspect both PowerShell matrix jobs on the final branch head. If .NET's File.Move behavior differs when the destination is a directory, preserve the required fail-closed behavior and cleanup. Do not broaden this patch into Android guest installation or host configuration.
