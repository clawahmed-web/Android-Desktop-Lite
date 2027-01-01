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


## Follow-up public-source review — 2026-12-30 08:13 Africa/Cairo

The current public GitHub page is presented as `Windy-Studio-Dev/EasyDroid`; its README's quick-start clone command still names `Windy-Xiaofei/EasyDroid`. Treat the organization page as the surfaced canonical project page, but preserve the clone-path discrepancy as a provenance note until the redirect/owner transfer is confirmed from GitHub repository metadata. Do not pin a release from the clone command alone.

The README now explicitly describes crosvm as the active virtualization backend and says the `qemu/` directory is historical patches, not part of the build. It reports an AOSP 12 image set of roughly 8.17 GB (10 files), a default 6 GiB userdata template, adjustable 1–16 GiB guest memory, and a gfxstream + ANGLE presentation path. It also says hardware Vulkan WSI remains unstable. The maintainer-reported 2026-12-27 status lists a Cromite-triggered crosvm crash, some game white screens, portrait-orientation problems and high audio latency. These remain upstream claims, not independent tests by Android Desktop Lite.

The public README declares GPL-3.0-or-later for first-party source, separate licenses for third-party components, and states that libhoudini/libndk are proprietary and not redistributed. This does not establish that a packaged guest image or all optional components are approved for our intended distribution model. Keep guest/backend pinning, per-component licensing, target-host WHPX/graphics evidence, performance, persistence and user approval as separate gates.

Source checked: https://github.com/Windy-Studio-Dev/EasyDroid (public page surfaced 2026-12-30; maintainer status dated 2026-12-27).

No artifact was downloaded, no terms were accepted, no source was copied, no Windows settings were changed, and no guest was launched. Patch 018 remains NOT RUN and Patch 021 remains BLOCKED.


## Windows hypervisor lifecycle check — 2026-12-30 09:13 Africa/Cairo

Android Developers' current hardware-acceleration guidance says WHPX is the recommended Windows acceleration route and states that the Android Emulator Hypervisor Driver (AEHD) is scheduled to be sunset on 2026-12-31. The guidance also lists Intel VT-x/EPT/Unrestricted Guest or AMD SVM/virtualization prerequisites. This is a platform lifecycle fact for the Android Emulator reference; it does not prove that EasyDroid's crosvm/WHPX build works on the intended host, and it does not authorize changing Windows features or firmware.

- Official source: https://developer.android.com/studio/run/emulator-acceleration
- Checked: 2026-12-30.
- Keep host virtualization observations unknown until collected read-only on the intended Windows host. Do not switch hypervisor features or reboot as part of this research update.
- EasyDroid's surfaced public repository page is Windy-Studio-Dev/EasyDroid, while its README clone command still names Windy-Xiaofei/EasyDroid; this remains a provenance discrepancy to resolve against repository metadata and immutable release records.
- No image or source artifact was downloaded, no terms were accepted, and no guest was installed or launched. Patch 018 remains NOT RUN; Patch 021 provider remains BLOCKED.


## Scheduled public-source check — 2026-12-30 10:13 Africa/Cairo

A fresh public lookup again resolves the surfaced EasyDroid project page to `Windy-Studio-Dev/EasyDroid`. Its README still gives a clone command using `Windy-Xiaofei/EasyDroid`; retain this as a clone-path/redirect provenance discrepancy until immutable repository metadata and release ownership are confirmed. The current README describes crosvm + WHPX as the active backend, AOSP 12 images, ANGLE, a roughly 8.17 GB image set, configurable memory and persistent userdata. It reports unresolved app crashes, game white screens, portrait orientation and audio latency. These are maintainer-reported claims, not independent target-host tests.

The README declares GPL-3.0-or-later for first-party source and separate terms for third-party components; it says proprietary libhoudini/libndk are not redistributed. This does not clear image, backend or optional component redistribution. No release was pinned, downloaded or installed; no terms were accepted and no Windows settings were changed. Patch 018 remains NOT RUN and Patch 021 provider remains BLOCKED.

Public source checked 2026-12-30: https://github.com/Windy-Studio-Dev/EasyDroid


## GitHub repository identity verification — 2026-12-30 12:14 Africa/Cairo

A direct GitHub repository metadata lookup was made for both `Windy-Xiaofei/EasyDroid` and `Windy-Studio-Dev/EasyDroid`. Both returned the same stable repository ID `1474285512` and canonical full name `Windy-Studio-Dev/EasyDroid`. This resolves the owner/path identity discrepancy: the old path redirects to the canonical repository. It does not independently pin or verify a release asset, guest-image manifest, redistribution rights, target-host WHPX behavior, persistence or performance.

The current PR #8 head is `0deb855e68e2d9c6fedf73932ef1a24105f2c679`, base `work/patch-022-runtime-candidate-review-20261230`, open and unmerged. Exact-head workflow lookup and combined status returned no entries. No artifact was downloaded, no terms accepted, no Windows setting changed, and no guest launched. Patch 018 remains NOT RUN; Patch 021 production provider remains BLOCKED.


## Fresh maintainer README review — 2026-12-30 12:14 Africa/Cairo

A fresh public search returned the current EasyDroid README. It confirms the canonical repository is `Windy-Studio-Dev/EasyDroid`; the old `Windy-Xiaofei/EasyDroid` clone URL remains in the README but GitHub repository metadata for both names returns the same repository ID `1474285512`. The identity issue is therefore resolved as a redirect/alias, not a second project.

The current README adds important distribution details to the candidate review:
- First-party source is GPL-3.0-or-later; earlier MIT releases retain their original terms.
- First-party logo/icon artwork is CC BY-SA 4.0, with trademark rights separately restricted.
- QEMU patches retain GPL-2.0-or-later obligations; crosvm, ANGLE, AOSP and Tauri retain their own licenses.
- libhoudini/libndk are proprietary and not redistributed by EasyDroid.
- The AOSP image set is built and published by the separate WindyAOSP repository; the README describes a manifest with per-file sizes and SHA-256 values, while the EasyDroid repository itself does not contain system-image binaries.
- The maintainer reports desktop boot and a working visible guest path, but also says the crosvm backend reached BOOT_COMPLETED only on an experimental branch. This is upstream-reported evidence, not an independently reproduced target-host test.

Source: https://github.com/Windy-Studio-Dev/EasyDroid (README checked 2026-12-30; status section dated 2026-12-27).

These facts refine provenance and licensing review but do not grant redistribution rights to WindyAOSP images or any third-party component. No release or image was downloaded; no terms accepted; no Windows configuration changed; no guest launched. Patch 018 remains NOT RUN and Patch 021 provider remains BLOCKED.
