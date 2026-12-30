# Runtime candidate evidence matrix — 2026-12-30

**Decision remains DEFERRED.** This matrix is a review template, not runtime approval or authorization to download, install, accept terms, or launch a guest.

| Gate | Required evidence | EasyDroid current record | Android Emulator reference |
|---|---|---|---|
| Exact source | Immutable source revision and official release URL | Not pinned in project decision | Not pinned |
| Guest image | Manifest, per-file SHA-256, API level, ABI and update provenance | README describes AOSP 12 image set; project has not independently pinned it | Existing local SDK/AVD must be inventoried read-only |
| Backend | Exact crosvm/backend version, host integration and source | crosvm + WHPX described; exact build not pinned | Emulator package/build must be inventoried |
| Licensing | Guest, backend, graphics, translation and redistribution review | GPL-3.0-or-later first-party; proprietary ARM translation is not redistributed by candidate | Each package/image term and distribution model requires separate review |
| Host prerequisites | Windows edition/build, WHPX and firmware virtualization observations | Unknown on intended host | Unknown on intended host |
| Graphics/input | Renderer, surface, mouse, keyboard, orientation and recovery evidence | Candidate README reports limitations; no target-host test | Reference only; not a persistent desktop guest product decision |
| Persistence | Reboot, userdata durability, resize and backup/restore evidence | Described features not verified by this project | Not evaluated |
| Performance | Repeatable cold start, idle, memory, CPU, GPU, frame pacing and storage baseline | No target-host measurements | No target-host measurements |
| User authorization | Explicit approval for exact candidate and local test | Not supplied | Not supplied |

## Reopen criteria

A candidate may advance only when every required row has an evidence link and exact version/hash. Proprietary or unclear components must be excluded unless their rights are independently established. Do not infer redistribution permission from source availability. Do not change Windows boot or hypervisor configuration as part of this research step.

## Next action

Use the read-only Android SDK/AVD reference inventory, if present, to collect installed package revisions and image metadata on the intended host. Compare it against a pinned EasyDroid release using the same criteria. Keep Patch 018 NOT RUN and Patch 021 provider BLOCKED until the user approves a specific test guest and all prerequisites are observed.
