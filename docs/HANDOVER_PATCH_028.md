# Patch 028 handoff

- Branch: `work/patch-028-matrix-input-guard-20270101`
- Runner implementation: `4c9c411d4a507618e1300d454e17726716e41815`
- Regression update: `e7e248587c8433ff65054db1499ff79471f2c142`
- Progress update: `5af25d6780970a3c8f201637790913d0839a62bf`
- PR: https://github.com/clawahmed-web/Android-Desktop-Lite/pull/12

The Patch 027 matrix runner now fails closed unless it receives exactly two distinct, non-empty executable names. It initializes the native child exit-code variable before each invocation. RuntimeAdapter.Tests.ps1 checks these static contracts.

Added `.github/workflows/runtime-adapter-matrix.yml` to run the local matrix on `windows-latest`. Exact source/test head `f5ef868603478e0f916e9b65906d6aa01bbe1bf9` passed run [53057686873](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53057686873): Windows PowerShell 5.1 and PowerShell 7 both reported passed with exit code 0. The run executes the simulated adapter contract suite, not a production Android guest.

Resume on Windows: run `pwsh -NoLogo -NoProfile -File .\tests\Invoke-RuntimeAdapterMatrix.ps1`; record each interpreter result and exact source/test SHA. Runtime selection, installation and guest launch remain blocked by unresolved provenance/licensing and host evidence. Keep Patch 018 NOT RUN.
