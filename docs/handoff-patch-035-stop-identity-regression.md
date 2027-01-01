# Android Desktop Lite — Patch 035 handoff
Date: 2027-01-01 (Africa/Cairo)

- Branch: `work/patch-035-fix-stop-observation-regression-20270101`.
- Parent: Patch 034 head `2ffdcdd4f0c15444764f522b79d732e3f0e3966a`.
- Fix commit: `2fc2e0498d5d6f59e046c94eb21ec58b3a92fd89`.
- The wrong-candidate stop test now returns a matching `ready` observation during Start, then a wrong-candidate `exited` observation during Stop. This lets the regression reach the intended stop validation.
- Previous exact-head PR workflow `53093352645` failed in both PowerShell 5.1 and PowerShell 7 at the precondition because the test returned the wrong candidate during Start. Other adapter and 256/257 boundary tests passed in both interpreters.
- Resume: inspect CI on the exact current branch HEAD; verify both PowerShell jobs and logs. Fix any failure before proceeding.
- Synthetic adapter test only; no production Android guest selected, installed, or launched. Patch 018 remains NOT RUN.
