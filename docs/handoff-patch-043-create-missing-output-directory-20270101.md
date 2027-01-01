# Patch 043 — create missing nested report directories

Branch: `work/patch-043-create-missing-output-directory-20270101`
Base Patch 042: `ba270e4b15918f6c07f50cfd50ebf7e2d7e7ab2e`

## Change
Extended `tests/HostProbe.Output.Tests.ps1` to write a host capability report under a two-level parent path that does not exist yet. The test requires the parent directories to be created, the output to parse as a complete versioned JSON report, and no temporary or backup files to remain.

## Verification
- Test commit: `15d366c1406c9c7494f00d4ae54f7061ccea3521`.
- Exact Windows PowerShell 5.1 / PowerShell 7 matrix is pending.
- This is synthetic host filesystem coverage only. No Android guest/provider selected, installed or launched; Patch 018 remains NOT RUN.

## Resume
Check the exact-head matrix on this branch. If either interpreter fails, inspect its job log and fix only the failing path behavior. Do not select/install a guest or change host settings.
