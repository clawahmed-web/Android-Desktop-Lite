# Android Desktop Lite runtime evidence handoff — 2026-12-30

## Verified GitHub state — 17:12 Africa/Cairo
- PR #8 is open and unmerged.
- Head branch: `work/patch-022-easydroid-evidence-checklist-20261230`.
- Exact HEAD: `0882620662856d9220a8b1f1cc17d290de53b5cf`.
- Base: `work/patch-022-runtime-candidate-review-20261230` at `bb8d68adbd619f6239a37d9d5acd5bd71c16b57d`.
- GitHub reports mergeable=true.
- Exact-head workflow runs: none. Combined status entries: none.
- The current PR contains 16 commits and remains stacked on PR #7. Do not merge this branch independently of its base chain or without explicit approval.

## Documentation consistency
- README, NEXT_PATCH and current handover agree that the product requires a genuine Android guest on Windows, not a launcher/mock.
- PROGRESS describes main-branch patch history; PR #8 is a separate documentation-only candidate-evidence branch. Do not treat the PR head as a new completed runtime patch.
- Patch 018 live guest start/stop remains NOT RUN.
- Patch 021 concrete provider remains BLOCKED pending a selected and approved runtime/backend and real readiness/exit observations.
- Synthetic callback tests do not constitute a live guest test.

## Candidate evidence boundary
- EasyDroid repository identity alias resolves to repository ID 1474285512 and canonical name Windy-Studio-Dev/EasyDroid.
- Current upstream README checked 2026-12-30 describes crosvm/WHPX, AOSP 12, ANGLE/gfxstream and a separate WindyAOSP release/image source.
- The upstream README reports a boot to AOSP 12 desktop and lists remaining app, orientation and audio issues as maintainer-reported status. These are not independently verified Android Desktop Lite tests.
- The upstream README states that a manifest lists per-file sizes and SHA-256 values. The exact WindyAOSP repository/release manifest and each image digest have not yet been retrieved or independently checked. A repository search for the exact name did not return a result; this is not proof that the upstream repository is absent.
- Licensing of guest images and each third-party component remains separate from first-party EasyDroid GPL source licensing.
- No installer or guest image was downloaded, no terms accepted, no Windows settings changed, and no guest launched.

## Current public reference checked 2026-12-30
The current EasyDroid public README is available at https://github.com/Windy-Studio-Dev/EasyDroid. It describes crosvm with WHPX on Windows and AOSP 12 images, and states that the image set is published separately by WindyAOSP. Its claims are upstream maintainer statements, not local host evidence.
Epic's Unreal Engine 5.9 Android emulator guidance is not evidence that an Android Studio emulator or EasyDroid satisfies this product's persistent Android desktop guest requirement.

Sources:
- https://github.com/Windy-Studio-Dev/EasyDroid
- https://dev.epicgames.com/documentation/en-us/unreal-engine/debugging-unreal-engine-projects-with-virtual-devices-using-the-android-emulator
- https://dev.epicgames.com/documentation/unreal-engine/creating-a-lowoverhead-mobile-project

## Resume
1. Identify the exact WindyAOSP repository and release URL from upstream's linked release page, then read the manifest without downloading images.
2. Independently verify every referenced image size and SHA-256; record license and redistribution evidence per artifact.
3. Keep source, guest images, graphics stack and optional translation components as separate licensing gates.
4. Obtain explicit approval for the exact candidate before any download, installation, terms acceptance or guest launch.
5. Only then perform reversible WHPX/guest start-readiness-stop-persistence tests on the intended Windows host.
