# Patch 027 handoff — Windows PowerShell matrix runner

Date: 2027-01-01
Branch: `work/patch-027-powershell-matrix-runner-20270101`
Base Patch 026 head: `f611ee1a0b9a59fde1d9d2ebb60683b1e4c3d4eb`
Implementation checkpoint before the handoff-only commit: `bd396ca8172c6078d45909974129cd9cf93c5f17`

## Change
Added `tests/Invoke-RuntimeAdapterMatrix.ps1`. It runs `RuntimeAdapter.Tests.ps1` in both `powershell.exe` (Windows PowerShell 5.1) and `pwsh.exe` (PowerShell 7), reports missing/failing interpreters, and exits non-zero unless both test processes succeed. Updated `PROGRESS.md` and `NEXT_PATCH.md` with the command.

## Command
```powershell
pwsh -NoLogo -NoProfile -File .\tests\Invoke-RuntimeAdapterMatrix.ps1
```

## Verification boundary
No PowerShell process exists in the current Linux execution environment (`pwsh` and `powershell` are both absent). No local test execution or GitHub Actions run is claimed for this exact head. Existing Patch 021 matrix success is historical and does not validate Patch 026/027.

## Resume
Run the command on a Windows host with both PowerShell editions available. Inspect both child test outputs and exit codes. Fix any failing test before continuing. Do not install an Android guest, select a runtime, accept third-party terms or change host settings as part of this patch.
