# Android Desktop Lite — Patch 035 handoff
Date: 2027-01-01 (Africa/Cairo)

- Branch: `work/patch-035-fix-stop-observation-regression-20270101`.
- Parent: Patch 034 head `2ffdcdd4f0c15444764f522b79d732e3f0e3966a`.
- Fix commit: `2fc2e0498d5d6f59e046c94eb21ec58b3a92fd89`.
- The wrong-candidate stop test now returns a matching `ready` observation during Start, then a wrong-candidate `exited` observation during Stop. This lets the regression reach the intended stop validation.
- Previous exact-head PR workflow `53093352645` failed in both PowerShell 5.1 and PowerShell 7 at the precondition because the test returned the wrong candidate during Start. Other adapter and 256/257 boundary tests passed in both interpreters.
- Exact-head PR CI passed on `ae560a09bd129c34d7ce1369fc9e3137c7766375`: Runtime adapter PowerShell matrix run [53099354277](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53099354277) passed; runtime evidence gate run [53099354280](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53099354280) passed in PowerShell 5.1 and PowerShell 7. The matrix includes the repaired observation regression.
- Resume: continue repository-only runtime provenance and host evidence review. Do not select or launch a guest until licensing, redistribution, host readiness and user approval are established.
- Synthetic adapter test only; no production Android guest selected, installed, or launched. Patch 018 remains NOT RUN.
