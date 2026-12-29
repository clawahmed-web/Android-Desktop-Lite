# Patch 021 evidence gate handoff — 2026-12-29

Branch: work/patch-021-runtime-evidence-gate-20261229
Base SHA: b59116eded0b9e6c26fac1ecb05da02f05cb2b4d

## Delivered
- Added a pure PowerShell evidence gate for a proposed Android guest/backend pair.
- Requires distinct pinned guest and backend IDs/versions, non-placeholder SHA-256 values, HTTPS source provenance, separate license and redistribution approvals, verified host hypervisor/graphics, a captured performance baseline, and explicit user approval.
- Returns structured readiness/errors and always reports mayStartRuntime=false. It does not download, install, launch, or modify host settings.
- Added synthetic tests for a complete record and fail-closed missing/unreviewed/invalid evidence.

## Verification boundary
Source and test committed. PowerShell execution and Windows CI have not been run in this GitHub API operation. The passing synthetic fixture only exercises the validator when run; it is not evidence that any actual runtime is selected or approved. Current runtime-selection decision remains DEFERRED.

## Resume
Run:
pwsh -NoLogo -NoProfile -File tests/RuntimeEvidenceGate.Tests.ps1
Then add the script to the existing Windows test workflow. Keep Patch 021 production adapter BLOCKED until a real exact guest/backend pair and all required reviews and target-host measurements are recorded. Do not install or launch anything.
