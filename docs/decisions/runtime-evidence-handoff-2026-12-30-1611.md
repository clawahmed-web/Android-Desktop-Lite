# Android Desktop Lite runtime evidence handoff — 2026-12-30 16:11 Africa/Cairo

## Verified GitHub state
- PR #8 is open and unmerged.
- Head branch: work/patch-022-easydroid-evidence-checklist-20261230.
- Exact HEAD at audit: 4588d678ac0aa1a7fc6d98e318c484feb7b07f1f.
- Base: work/patch-022-runtime-candidate-review-20261230 at bb8d68adbd619f6239a37d9d5acd5bd71c16b57d.
- GitHub currently reports mergeable=true.
- Exact-head workflow runs: none. Combined status entries: none.

## Documentation consistency
- README, NEXT_PATCH and current handover agree that the product requires a genuine Android guest on Windows, not a launcher/mock.
- PROGRESS describes main-branch patch history; PR #8 is a separate documentation-only candidate-evidence branch. Do not treat the PR head as a new completed runtime patch.
- Patch 018 live guest start/stop remains NOT RUN.
- Patch 021 concrete provider remains BLOCKED pending a selected and approved runtime/backend and real readiness/exit observations.
- The handover mentions tested Patch 021 observation/deadline infrastructure; synthetic callback tests do not constitute a live guest test.

## Candidate evidence boundary
- EasyDroid repository identity alias resolves to repository ID 1474285512 and canonical name Windy-Studio-Dev/EasyDroid.
- Maintainer documentation describes crosvm/WHPX, AOSP 12 and a separate WindyAOSP image source. These are upstream claims, not target-host observations.
- No immutable guest image manifest and independently verified per-file hashes have been accepted into this project.
- Licensing of guest images and each third-party component remains separate from first-party source licensing.
- No installer or guest image was downloaded, no terms accepted, no Windows settings changed, and no guest launched.

## Current public reference checked 2026-12-30
Epic's Unreal Engine 5.9 Android emulator guidance describes an Android Studio virtual device for launching/debugging UE Android builds and specifies at least 4 GB RAM for that UE emulator use case. This is not evidence that an Android Studio emulator or EasyDroid satisfies this product's persistent Android desktop guest requirement. The low-overhead mobile project guidance recommends starting with minimal rendering features and Low scalability, but that applies to a future Unreal Android delivery profile, not the Windows-hosted Android runtime selection.

Sources:
- https://dev.epicgames.com/documentation/en-us/unreal-engine/debugging-unreal-engine-projects-with-virtual-devices-using-the-android-emulator
- https://dev.epicgames.com/documentation/unreal-engine/creating-a-lowoverhead-mobile-project

## Resume
1. Inspect the exact WindyAOSP manifest and release provenance read-only.
2. Independently verify every referenced image size and SHA-256; record license and redistribution evidence per artifact.
3. Keep source, guest images, graphics stack and optional translation components as separate licensing gates.
4. Obtain explicit approval for the exact candidate before any download, installation, terms acceptance or guest launch.
5. Only then perform reversible WHPX/guest start-readiness-stop-persistence tests on the intended Windows host.
