# Runtime candidate evidence matrix

This matrix is a review template, not runtime approval or authorization to download, install, accept terms, or launch a guest.

| Gate | Required evidence | EasyDroid current record | Android Emulator reference |
|---|---|---|---|
| Exact source | Immutable source revision and official release URL | Repository identity needs reconciliation: public search result is `Windy-Studio-Dev/EasyDroid`, while the README clone command names `Windy-Xiaofei/EasyDroid`. Do not pin or consume a release until the canonical owner/repository and release provenance are verified. | Installed SDK package revisions and AVD image metadata must be inventoried read-only |
| Guest image | Manifest, per-file SHA-256, API level, ABI and update provenance | README describes an AOSP 12 image set; project has not independently pinned it | Existing local SDK/AVD only; no image acquisition approved |
| Backend | Exact crosvm/backend version, host integration and source | crosvm + WHPX described; exact downstream build not pinned | Android Studio Emulator package and hypervisor mode must be inventoried |
| Licensing | Guest, backend, graphics, translation and redistribution review | README declares GPL-3.0-or-later for first-party source; proprietary ARM translation is not redistributed by candidate. Component-level rights still require review. | Each package/image term and distribution model requires separate review |
| Host prerequisites | Windows edition/build, WHPX and firmware virtualization observations | Unknown on intended host | Unknown on intended host |
| Graphics/input | Renderer, surface, mouse, keyboard, orientation and recovery evidence | Candidate README reports limitations; no target-host test | Official Unreal guidance describes Android Emulator as a virtual-device test target, not a persistent Windows desktop guest |
| Persistence | Reboot, userdata durability, resize and backup/restore evidence | Described features not verified by this project | Not evaluated |
| Performance | Repeatable cold start, idle, memory, CPU, GPU, frame pacing and storage baseline | No target-host measurements | No target-host measurements |
| User authorization | Explicit approval for exact candidate and local test | Not supplied | Not supplied |

## Public evidence checked — 2026-12-30

The public EasyDroid GitHub result surfaced in this run describes a crosvm/WHPX Android emulator, AOSP 12, ANGLE and a Windows 10/11 x64 host. Its README reports a roughly 8.17 GB image set, mutable userdata, configurable memory, and unresolved issues including some application crashes, game white screens, portrait orientation and audio latency. These are maintainer-reported project claims, not independent tests by Android Desktop Lite:
- https://github.com/Windy-Studio-Dev/EasyDroid

The repository identity is inconsistent across surfaced public metadata and the README clone URL (`Windy-Xiaofei/EasyDroid`). Resolve that discrepancy before treating any tag, release, manifest or license file as belonging to a pinned candidate.

The upstream crosvm project documents WHPX as a Windows backend, but its hypervisor guide says WHPX is not tested upstream; downstream maintainers are expected to test it on their specialized host configurations. This reinforces the need for target-host evidence rather than assuming upstream support proves this product's runtime:
- https://github.com/google/crosvm
- https://www.crosvm.dev/book/hypervisors.html

Epic's Unreal Engine 5.9 documentation describes the Android Studio Emulator as a way to launch and debug Android builds on virtual devices. That is a testing reference, not evidence that the emulator meets this product's persistent Android desktop guest requirements:
- https://dev.epicgames.com/documentation/en-us/unreal-engine/debugging-unreal-engine-projects-with-virtual-devices-using-the-android-emulator
- https://dev.epicgames.com/documentation/unreal-engine/packaging-android-projects-in-unreal-engine?lang=en-US

## Reopen criteria

A candidate may advance only when every required row has an evidence link and exact version/hash. Proprietary or unclear components must be excluded unless their rights are independently established. Do not infer redistribution permission from source availability. Do not change Windows boot or hypervisor configuration as part of this research step.

## Next action

First resolve the canonical EasyDroid repository identity and inspect its immutable release/tag, manifest, licensing and third-party notices. Then use the read-only Android SDK/AVD reference inventory, if present, to collect installed package revisions and image metadata on the intended host. Compare both candidates using the same criteria. Keep Patch 018 NOT RUN and Patch 021 provider BLOCKED until the user approves a specific test guest and all prerequisites are observed.

## Repository checkpoint — 2026-12-30 07:08 Africa/Cairo

- Current main-branch progress record reports 19/200 patches complete.
- Patch 018 live guest acceptance remains NOT RUN; Patch 021 provider remains BLOCKED pending an approved guest and Windows backend.
- PR #8 is documentation-only and stacked on PR #7; it is not a selected runtime, provider implementation, or completion of Patch 018/021.
- No host observations, SDK/AVD inventory, guest acquisition, or runtime launch occurred in this review.
- No EasyDroid release was downloaded and no terms were accepted.
