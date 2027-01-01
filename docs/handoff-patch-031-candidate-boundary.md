# Patch 031 — Candidate limit boundary handoff

Added `tests/RuntimeAdapter.Boundary.Tests.ps1` to assert exactly 256 candidates are accepted and 257 are rejected. Updated `.github/workflows/runtime-adapter-matrix.yml` to run this after the Windows PowerShell 5.1 / PowerShell 7 matrix.

Branch: `work/patch-031-candidate-boundary-20270101`
Test commit: `0e474d4e68ca7a1dbaf94afdaa894523dccc9e4a`
Workflow commit: `8e66993f7504fa03a1a0e5d8d4945f3f4662c5f2`

Exact-head CI pending. Simulated adapter only; no production Android guest/runtime was installed or launched.

Resume: inspect both PowerShell matrix jobs and the 256/257 boundary step. Keep guest/provider licensing and host-readiness gates closed.

Verification update: PR workflow [53074072512](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53074072512) passed the Windows PowerShell 5.1/PowerShell 7 matrix and the exact 256/257 boundary step. Simulation-only; no production Android guest/runtime is claimed.