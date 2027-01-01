# Patch 035 — exact-head CI reconciliation (2027-01-01)

Current source branch checkpoint before this note: `3b2e6c92a3da2905ea747a8044deadc1671e51c7`.

Exact-head GitHub Actions evidence:
- Runtime adapter PowerShell matrix: [53105507416](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53105507416) — completed successfully.
- Runtime evidence gate tests: [53105507414](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53105507414) — completed successfully.

These workflows validate the PowerShell adapter/evidence contracts only. They do not prove a production Android guest is selected, installed, or launched. Patch 018 remains NOT RUN; no host virtualization or graphics evidence is inferred from CI.

Resume boundary: keep runtime selection blocked until a specific guest/backend pair, exact versions and hashes, licensing/redistribution review, intended Windows-host virtualization/graphics checks, performance baseline, and explicit user approval are present. Then perform the documented reversible start/readiness/stop/cleanup procedure on that host.
