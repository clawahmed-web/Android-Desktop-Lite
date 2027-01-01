# Patch 037 handoff — observation identity shape guard

- Added negative regressions for array-valued candidate identity and empty guest instance GUID in runtime observations.
- Existing runtime code already rejects non-string candidate IDs and empty/mismatched instance IDs; this patch locks those edge cases into the observation contract.
- Synthetic PowerShell tests only. No Android guest selected or launched; Patch 018 remains NOT RUN.
- Run the Windows PowerShell 5.1 and PowerShell 7 matrix on the exact PR head and inspect both job logs.
