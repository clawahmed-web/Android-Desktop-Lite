# Patch 055 — EasyDroid candidate evidence handoff (2027-01-02)

- Branch: `work/patch-055-easydroid-candidate-evidence-20270102`
- Base: Patch 054 head `91673c2012985ba2e54c67faae7c2283359769ce`.
- Scope: read-only research and inventory/test alignment; no runtime downloaded, installed, launched or selected.
- EasyDroid upstream status dated 2026-12-27 reports crosvm + WHPX reaching an AOSP 12 desktop and describes ANGLE/OpenGL ES. Known limitations include app/game rendering, orientation and audio latency.
- AOSP images are maintained separately by WindyAOSP, about 8.17 GB in the upstream description. Exact release and hashes are not pinned. Proprietary libhoudini/libndk are not redistributed by upstream.
- First-party EasyDroid source is GPL-3.0-or-later. Guest image provenance, full component licenses, security update cadence and redistribution rights remain unresolved.
- Inventory marks the candidate unreviewed and not-evaluated. It is not selected or approved.
- Regression test now requires five entries and protects the unapproved state.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI is required. No local PowerShell execution is claimed.
- Patch 018 remains NOT RUN. No Windows boot setting changed and no owner approval was inferred.
- Next: verify image manifest/hash and licensing without downloading the guest; only then request explicit approval for a user-controlled POC.

## Exact-head verification reconciliation
- First run `53295661408` failed on an over-specific row-layout assertion in the new comparison regression; all seven existing suites passed in both interpreters.
- Corrected assertion commit: `2fe0322bced949b2f2931346d5c5358e56220246`.
- Exact-head run [53295865642](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53295865642) passed. Both Windows PowerShell 5.1 and PowerShell 7 passed all eight suites.
- This is candidate-inventory and synthetic host/lifecycle validation only. No Android guest boot or desktop integration is claimed; Patch 018 remains NOT RUN.
