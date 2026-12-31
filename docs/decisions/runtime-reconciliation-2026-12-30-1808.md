# Runtime evidence reconciliation — 2026-12-30 18:08 Africa/Cairo

## Current PR state
- PR #8: open, unmerged, mergeable.
- Head branch: work/patch-022-easydroid-evidence-checklist-20261230.
- Exact head: fa5b78b013e92b19f54ae138fdaa5c619df033d3.
- Base: work/patch-022-runtime-candidate-review-20261230.
- No Actions run is recorded for PR #8's current head.

## Important separate evidence
PR #6 is a different branch based on main: work/patch-021-runtime-evidence-gate-20261229. Its latest inspected head is 5649fb659314643556b94cf38afb325c175ebbe1. Actions run 52615727039 completed successfully on that exact head for the Runtime evidence gate tests. This validates the repository-only fail-closed evidence gate, not an Android guest runtime. It must not be attributed to PR #8.

## Candidate boundary
The current public EasyDroid README describes crosvm/WHPX, AOSP 12 and a separate WindyAOSP image source with a manifest containing per-file size and SHA-256. These are upstream maintainer statements. The exact WindyAOSP repository/release manifest and image digests have not been retrieved and independently verified in this task. No runtime is selected or approved.

## Safety and acceptance
- Patch 018 guest start/readiness/stop/timeout/cleanup: NOT RUN.
- Patch 021 production provider: BLOCKED pending an approved guest/backend and host evidence.
- No terms accepted, artifacts downloaded/installed, guest launched, or Windows boot settings changed.
- The evidence validator is fail-closed and does not start a process.

## Next work
1. Locate the exact WindyAOSP repository and release manifest from an authoritative upstream link.
2. Verify each manifest entry, size and SHA-256 against official release assets before any acquisition.
3. Review redistribution terms for first-party and third-party components.
4. Keep runtime selection deferred until host virtualization/graphics and performance evidence plus explicit user approval exist.
5. Do not describe PR #6's successful evidence-gate CI as runtime validation or as CI for PR #8.