# Android Desktop Lite — Run 15 runtime provenance handoff

Date: 2026-12-31 09:11 Africa/Cairo

## GitHub state
- PR #8 is open and unmerged.
- Head: work/patch-022-easydroid-evidence-checklist-20261230
- Exact PR HEAD: 283baf45260a89d8fca9bb1b88ed94b3cd596c36
- Base: work/patch-022-runtime-candidate-review-20261230
- PR #7 and PR #6 remain separate stacked evidence work.

## Project state
README/AGENTS/NEXT_PATCH state: 19/200 accepted; Patch 018 live guest proof of concept NOT RUN; Patch 021 concrete provider BLOCKED pending approved guest/backend and host evidence. The current PR #8 is evidence documentation, not runtime implementation.

## New provenance issue to resolve
The fetched handoff records WindyDroid v0.1.0 assets named with houdini/libndk and a license conflict: repository customization source Apache-2.0 does not grant redistribution rights to proprietary translation binaries. Do not select or redistribute those variants without component-level authorization. The 195-byte SHA256SUMS asset content and exact image mapping remain unverified.

## Resume
1. Inspect the small SHA256SUMS release asset metadata/content only; do not download large images.
2. Map each listed digest to a precise asset and verify GitHub asset digest/size consistency.
3. Resolve licenses for AOSP, kernel, graphics, translation and optional Google components independently.
4. Keep runtime selection deferred and do not alter Windows virtualization/security settings.
5. After an explicitly approved candidate only, run reversible host and guest start/readiness/stop/persistence tests.

No runtime was downloaded, installed or launched. No host setting changed.