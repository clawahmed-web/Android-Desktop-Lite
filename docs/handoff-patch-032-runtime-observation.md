# Patch 032 — Runtime guest observation identity handoff

Branch: work/patch-032-runtime-observation-contract-20270101
Base Patch 031: 4bac5c42e129747d25b35298904ba6208348b5cd

Added tests/RuntimeAdapter.Observation.Tests.ps1. The synthetic Runtime-mode adapter test checks that start returns success only after a ready observation for the same candidate and instance, stop returns success only after an exited observation for that same instance, and a mismatched instance observation is rejected. The matrix runner executes RuntimeAdapter.Tests.ps1, RuntimeAdapter.Boundary.Tests.ps1 and this observation test under both Windows PowerShell 5.1 and PowerShell 7.

Test commit: e411dbbed4dbe21d656c2170f3b17531c5f79870
Workflow commit: 1bf1c9666f98de74871a0c16fcf7a0ce67868811
Progress commit: 08f97f6d979ad1cb79daf6f82416b2b0128ee23c
Next-patch commit: 126864d0826757e5baed4d5015b9b202959fa1c5

No production Android guest was selected, installed or launched. This synthetic contract test does not satisfy Patch 018. Guest/backend selection remains blocked by the unresolved licensing/redistribution evidence and unknown intended Windows host readiness.

Resume: inspect exact-head GitHub Actions for both Windows PowerShell 5.1 and PowerShell 7. Repair failures before extending provider integration. Keep user approval and host safety gates closed.


Matrix coverage update: tests/Invoke-RuntimeAdapterMatrix.ps1 now runs all three suites under both interpreters. Runner commit: 8dc493893c625abd02d392d385da45dfba5ae34c. Workflow commit: c633c1ba618fcd3eb912cc73a406217da1bbd83d. CI is pending for the updated head.
