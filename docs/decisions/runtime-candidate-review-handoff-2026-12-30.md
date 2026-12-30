# Runtime candidate review handoff — 2026-12-30

## Repository scope
Android Desktop Lite only. This update continues Patch 022 on its existing work branch and does not change `main`.

## New public evidence
- Public EasyDroid project page surfaced as `Windy-Studio-Dev/EasyDroid`; the README quick-start clone command uses `Windy-Xiaofei/EasyDroid`. Preserve this as a source-provenance discrepancy until GitHub metadata confirms the canonical redirect/transfer.
- Maintainer README identifies crosvm as the active backend; the `qemu/` folder is historical patch material, not the current build backend.
- Maintainer-reported AOSP 12 image set is about 8.17 GB; default userdata template is 6 GiB; memory is configurable from 1–16 GiB.
- The README reports gfxstream + ANGLE for the current presentation path and says hardware Vulkan WSI is not stable.
- The maintainer's 2026-12-27 status lists unresolved app crash, game white-screen, portrait orientation and audio-latency issues.
- First-party source is declared GPL-3.0-or-later; third-party components retain their own licenses; libhoudini/libndk are described as proprietary and not redistributed.

## Verification boundary
All runtime feature statements above are maintainer-reported, not independently tested by this project. No artifact was downloaded, no terms accepted, no source copied, no host settings changed, and no guest launched. No PowerShell or Windows host test was run in this cycle.

## State
- Runtime remains unselected.
- Patch 018: NOT RUN.
- Patch 021 provider: BLOCKED.
- Source matrix update commit: `653d6797e08675f03009c9caa2ae28e25f1f59c3`.

## Resume
Resolve the GitHub repository redirect/ownership history, pin an immutable source revision and exact release, inspect the WindyAOSP manifest and per-file hashes, then review every component license and redistribution path. Only after the user approves an exact candidate should the intended Windows host be probed and Patch 018 start/stop acceptance attempted.
