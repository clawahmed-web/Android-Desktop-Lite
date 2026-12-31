# Android Desktop Lite Run 27 — runtime evidence reconciliation

Date: 2026-12-31 (Africa/Cairo)

## GitHub evidence
- PR #8 remains open and unmerged.
- PR #8 head: work/patch-022-easydroid-evidence-checklist-20261230 at 283baf45260a89d8fca9bb1b88ed94b3cd596c36.
- PR #8 is documentation/evidence work; it does not establish an installed or booted guest.
- Earlier passing evidence-gate CI belongs to PR #6 and its own SHA, not PR #8.

## Current candidate boundary
EasyDroid's public README describes crosvm/WHPX and AOSP 12 with a separate image source. This is upstream maintainer information, not a reproduced host test. The WindyDroid release provenance notes record an unresolved redistribution conflict for bundled ARM translation components. Do not select, download, install or redistribute those images until component-level rights are resolved and the exact manifest/digests are inspected.

## Acceptance state
- Patch 018 live guest start/readiness/stop/persistence: NOT RUN.
- Patch 021 production provider: BLOCKED.
- No image or installer downloaded; no terms accepted; no Windows settings changed; no guest launched.

## Resume
1. Retrieve the exact linked release manifest and checksum file as text/metadata only.
2. Map each image and archive to size and SHA-256; distinguish GitHub asset digests from locally recomputed file hashes.
3. Resolve third-party redistribution rights separately from first-party source licensing.
4. Only after explicit approval, perform reversible WHPX and guest lifecycle tests on the intended Windows host.

No source behavior or runtime was changed in this checkpoint; no PowerShell or CI test was run.
