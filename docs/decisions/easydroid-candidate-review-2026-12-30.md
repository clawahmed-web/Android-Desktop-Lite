# Candidate review: EasyDroid — 2026-12-30

**Decision: NOT SELECTED / DEFERRED.** This is a research record, not approval to download, install, redistribute, or launch the candidate.

## Public evidence reviewed

Repository: https://github.com/Windy-Studio-Dev/EasyDroid

The public repository describes EasyDroid as a Windows Android emulator using crosvm with WHPX, an AOSP 12-based guest, ANGLE graphics, and a Tauri/Rust desktop application. Its README reports a Windows 10/11 x64 host, WebView2, Windows Hypervisor Platform and firmware virtualization prerequisites. It describes guest images totaling about 8.17 GB and lists unresolved issues including application crashes, some game blank screens, orientation behavior and audio latency. The README identifies GPL-3.0-or-later for first-party source and explicitly says libhoudini/libndk are proprietary and not redistributed.

## Compatibility and distribution findings

- The crosvm/WHPX approach is directionally relevant to a Windows-hosted guest, but the candidate is a separate emulator product, not a drop-in runtime adapter.
- AOSP 12 must be assessed for current security maintenance and the intended app/API/ABI compatibility before any selection.
- The proprietary ARM translation components are a material blocker for bundling or redistribution. No redistribution permission is inferred.
- The large image set is a concern for low-storage devices and installation/update reliability.
- Reported graphics, orientation, stability and audio limitations require target-host testing; README claims are not acceptance evidence for Android Desktop Lite.
- GPL obligations for any source integration and all third-party notices must be reviewed independently. No source is copied by this review.

## Required evidence before reconsideration

1. Pin exact source revision, release, image manifest and SHA-256 for every component.
2. Establish AOSP security/update provenance and target app compatibility.
3. Obtain independent legal review of GPL obligations and proprietary component use; do not bundle restricted components.
4. Confirm Windows host WHPX/firmware support on the intended machine without changing boot settings.
5. Run the reversible guest start/readiness/stop procedure only after explicit user approval and terms review.
6. Capture performance, graphics, input, persistence and storage evidence on the target host.

## Current project status

- Runtime selection remains DEFERRED.
- Production provider remains BLOCKED.
- Patch 018 live guest acceptance remains NOT RUN.
- No artifact was downloaded; no terms were accepted; no host settings were changed.
- No runtime can be started based on this review.

## Resume

Compare the candidate against the existing Android Emulator reference using exact pinned versions and the same licensing, host and performance evidence requirements. Do not promote EasyDroid solely because its README reports a successful boot.


## Handoff checkpoint
- Branch head: `86cfed29c77ab829df72147e7a9d3af9d99e5291`.
- PR: https://github.com/clawahmed-web/Android-Desktop-Lite/pull/7.
- Documentation-only research. Runtime selection remains deferred; no test/build/guest launch is claimed.
