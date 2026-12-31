# Android Desktop Lite Run 19 — runtime evidence checkpoint

Date: 2026-12-31 13:13 Africa/Cairo

## Authoritative GitHub state
- PR #8 is open and unmerged.
- Head branch: work/patch-022-easydroid-evidence-checklist-20261230
- Exact PR HEAD: 283baf45260a89d8fca9bb1b88ed94b3cd596c36
- Base: work/patch-022-runtime-candidate-review-20261230 at bb8d68adbd619f6239a37d9d5acd5bd71c16b57d
- Exact-head pull_request workflow lookup returned no runs.

## Evidence and decision
PR #8 records a runtime evidence matrix and pins WindyDroid v0.1.0 release metadata. The release is a prerelease, not an immutable approved runtime. Its archive metadata exposes SHA-256 digests, but no large image archive was downloaded and no local recomputation or per-file guest image verification is claimed.

A material licensing conflict remains: WindyDroid release notes describe bundled houdini/libndk, while EasyDroid states those proprietary translation components are not redistributed by EasyDroid. Do not infer redistribution permission from the first-party repository license. Runtime selection remains deferred.

## Acceptance state
- Patch 018 live guest start/stop: NOT RUN.
- Patch 021 production provider: BLOCKED.
- No guest image downloaded, no terms accepted, no host configuration changed, no guest boot and no Windows WHPX acceptance are claimed.

## Resume
1. Obtain and inspect the authoritative per-file image manifest and compare declared sizes/digests with release metadata.
2. Resolve redistribution rights for all proprietary components before acquisition or packaging.
3. Keep runtime gate fail-closed until guest, backend, host prerequisites and user authorization are evidenced.
4. Only then perform the reversible Windows start/readiness/stop/cleanup procedure.
