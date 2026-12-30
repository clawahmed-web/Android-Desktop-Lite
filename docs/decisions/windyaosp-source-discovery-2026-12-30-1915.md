# WindyAOSP source discovery — 2026-12-30 19:15 Africa/Cairo

## New upstream evidence
The current EasyDroid README was fetched from the canonical public repository and explicitly links:
- WindyAOSP device-tree repository: https://github.com/Windy-Studio-Dev/WindyAOSP
- WindyAOSP releases: https://github.com/Windy-Studio-Dev/WindyAOSP/releases
- WindyDroid device-tree/build-maintenance repository: https://github.com/Windy-Studio-Dev/WindyDroid

This resolves the exact public repository and release-page URLs that earlier notes said were not identified. The README distinguishes WindyAOSP image publishing from WindyDroid device-tree/build maintenance. Do not conflate these repositories.

## What remains unverified
- The WindyAOSP repository page and manifest could not be retrieved through the connected GitHub file action in this run; opening the repository page through web access also failed.
- Therefore the current manifest contents, immutable release tag, per-image byte sizes and SHA-256 values remain unverified.
- No image was downloaded and no digest was recomputed.
- No license or redistribution permission is inferred from the EasyDroid source license.
- No runtime was selected, installed or launched; Windows settings were not changed.

## Upstream maintainer claims (not local acceptance)
The EasyDroid README checked on 2026-12-30 describes crosvm/WHPX, AOSP 12, ANGLE/gfxstream and a separate WindyAOSP image release. It reports a desktop boot on an experimental backend and documents unresolved compatibility/audio/orientation issues. These remain upstream claims, not Android Desktop Lite test results.

## Resume
1. Retrieve WindyAOSP README, release metadata and manifest from the exact URLs above.
2. Pin an immutable release/tag and verify each manifest entry against official asset metadata.
3. Independently calculate SHA-256 only after an approved download; do not download in this evidence-only stage.
4. Review first-party image and third-party component licenses separately.
5. Keep Patch 018 NOT RUN and Patch 021 production provider BLOCKED until exact candidate, host prerequisites and explicit user authorization exist.
