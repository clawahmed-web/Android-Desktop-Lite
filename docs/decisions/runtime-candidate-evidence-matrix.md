# Runtime candidate evidence matrix

This matrix is a review template, not runtime approval or authorization to download, install, accept terms, or launch a guest.

| Gate | Required evidence | EasyDroid current record | Android Emulator reference |
|---|---|---|---|
| Exact source | Immutable source revision and official release URL | Not pinned in project decision | Installed SDK package revisions and AVD image metadata must be inventoried read-only |
| Guest image | Manifest, per-file SHA-256, API level, ABI and update provenance | README describes AOSP 12 image set; project has not independently pinned it | Existing local SDK/AVD only; no image acquisition approved |
| Backend | Exact crosvm/backend version, host integration and source | crosvm + WHPX described; exact build not pinned | Android Studio Emulator package and hypervisor mode must be inventoried |
| Licensing | Guest, backend, graphics, translation and redistribution review | GPL-3.0-or-later first-party; proprietary ARM translation is not redistributed by candidate | Each package/image term and distribution model requires separate review |
| Host prerequisites | Windows edition/build, WHPX and firmware virtualization observations | Unknown on intended host | Unknown on intended host |
| Graphics/input | Renderer, surface, mouse, keyboard, orientation and recovery evidence | Candidate README reports limitations; no target-host test | Official Unreal guidance describes Android Emulator as a virtual-device test target, not a persistent Windows desktop guest |
| Persistence | Reboot, userdata durability, resize and backup/restore evidence | Described features not verified by this project | Not evaluated |
| Performance | Repeatable cold start, idle, memory, CPU, GPU, frame pacing and storage baseline | No target-host measurements | No target-host measurements |
| User authorization | Explicit approval for exact candidate and local test | Not supplied | Not supplied |

## Public reference checked — 2026-12-30

Epic's Unreal Engine 5.9 documentation describes the Android Studio Emulator as a way to launch and debug Android builds on virtual devices. Its documented baseline for Unreal testing calls for at least 4 GB RAM and storage roughly twice the packaged game's size. This is a testing reference, not evidence that the emulator meets this product's persistent Android desktop guest requirements:
- https://dev.epicgames.com/documentation/en-us/unreal-engine/debugging-unreal-engine-projects-with-virtual-devices-using-the-android-emulator
- https://dev.epicgames.com/documentation/unreal-engine/packaging-android-projects-in-unreal-engine?lang=en-US

## Reopen criteria

A candidate may advance only when every required row has an evidence link and exact version/hash. Proprietary or unclear components must be excluded unless their rights are independently established. Do not infer redistribution permission from source availability. Do not change Windows boot or hypervisor configuration as part of this research step.

## Next action

Use the read-only Android SDK/AVD reference inventory, if present, to collect installed package revisions and image metadata on the intended host. Compare it against a pinned EasyDroid release using the same criteria. Keep Patch 018 NOT RUN and Patch 021 provider BLOCKED until the user approves a specific test guest and all prerequisites are observed.


## Repository checkpoint — 2026-12-30 04:07 Africa/Cairo

- The current main-branch progress record reports 19/200 patches complete. Patch 018 live guest acceptance remains NOT RUN; Patch 021 provider remains BLOCKED pending an approved guest and Windows backend.
- PR #8 is a documentation-only evidence matrix stacked on PR #7; it is not a selected runtime, provider implementation, or completion of Patch 021/018.
- The open PR chain must be reviewed as a chain. Do not independently merge Patch 022 research/evidence branches into main or infer that SDK inventory means Android Guest readiness.
- No new host observations, SDK/AVD inventory, guest acquisition, or runtime launch occurred in this review.
- Resume only after a specific guest/backend is selected and its license, provenance, hashes, host prerequisites, and user authorization are evidenced.


## Windows hypervisor lifecycle update — 2026-12-30 05:14 Africa/Cairo

Android Developers' current Windows acceleration guidance says WHPX is the recommended Windows hypervisor path. It also states that the Android Emulator hypervisor driver (AEHD) is scheduled for sunset on 2026-12-31, with Windows users expected to transition to WHPX by the end of 2026. This makes AEHD a poor new dependency for a long-lived runtime selection. Do not disable Hyper-V, Core Isolation or other security features to force an alternate driver; evaluate WHPX without changing host configuration. The intended host's firmware virtualization and WHPX state remain unknown until read-only host evidence is collected.

Public source checked in this run:
- https://developer.android.com/studio/run/emulator-acceleration

This updates the Android Emulator test-reference comparison only. It does not select Android Emulator as the product guest, approve EasyDroid, authorize installation, or satisfy Patch 018/021.
