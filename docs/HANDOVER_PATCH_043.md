# Patch 043 handover — invalid Windows output filename

Date: 2027-01-01
Branch: work/patch-043-invalid-output-path-regression-20270101
Base: ba270e4b15918f6c07f50cfd50ebf7e2d7e7ab2e
Test commit: d985386868e800b7c6a661e177ae9ddfcc1ebbbe

## Change
Added a Windows-specific regression for an output filename containing the invalid character `<`. The host capability report writer must fail, create no report, and leave no temporary or backup files.

## Verification
Exact-head Windows PowerShell 5.1 / PowerShell 7 matrix is pending. This is synthetic host filesystem coverage only. No Android runtime/provider was selected, installed or launched; Patch 018 remains NOT RUN.

## Resume
Inspect both interpreter results on the final branch SHA. Fix any cross-version failure before adding another patch. Keep runtime selection blocked until licensing, redistribution and intended Windows host evidence are approved.

## Verification update
- GitHub Actions run [53142831844](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53142831844) passed on code/test SHA `d985386868e800b7c6a661e177ae9ddfcc1ebbbe`.
- The Windows PowerShell 5.1 and PowerShell 7 matrix both passed all five suites, including `HostProbe.Output.Tests.ps1` with invalid filename, parent-file collision, directory target, locked destination and cleanup cases.
- Exact docs-updated branch-head verification is still required after this handover update. No Android guest/runtime test was run.
