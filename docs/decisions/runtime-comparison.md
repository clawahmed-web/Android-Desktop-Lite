# Runtime candidate comparison

**Reviewed:** 2027-01-02  
**Decision:** No runtime or guest image is selected. No candidate is approved for redistribution. This is source research only; the Android guest proof of concept remains NOT RUN.

This comparison covers five entries in runtime-components.json. QEMU is a backend, not a guest. EasyDroid is a Windows desktop emulator project using crosvm/WHPX and a separately maintained AOSP guest image; upstream claims are not host verification.

## Qualitative scorecard

Evidence states are used instead of a misleading total. “Documented” describes upstream documentation, not validation on this host. “Limited” records an upstream limitation. “Historical” means an older release. “UNKNOWN” means evidence is absent.

| Criterion | Google Android Emulator | Bliss OS | Android-x86 | QEMU | EasyDroid |
|---|---|---|---|---|---|
| Windows x64 host | Documented | UNKNOWN | UNKNOWN | Backend documented | Windows 10/11 x64, WebView2 and WHPX prerequisites documented |
| Android guest | SDK images; exact image unpinned | New public images paused | Historical stable ISO | None | AOSP 12 image set described; exact image unpinned |
| Acceleration | WHPX documented | WHPX UNKNOWN | UNKNOWN | WHPX documented | crosvm + WHPX described |
| Graphics | Renderer/device UNKNOWN | Limited VM drivers | UNKNOWN | Legacy VGA limitation | ANGLE/OpenGL ES described; hardware Vulkan WSI and some games unstable upstream |
| Maintenance/security | Image patch level UNKNOWN | Public images paused | Historical | Backend active; guest separate | Project updated 2026-12-27; guest patch cadence UNKNOWN |
| License/distribution | Not approved | Not approved | Not approved | Not approved | First-party GPL-3.0-or-later; guest and proprietary component rights unresolved |

No total is calculated: legal clearance, security maintenance, guest availability and host compatibility are independent gates.

## Evidence by candidate

- **Google Android Emulator:** Windows 10 x64 and WHPX are documented. SDK terms and exact image terms require review. [Requirements](https://developer.android.com/studio/run/emulator) · [Acceleration](https://developer.android.com/studio/run/emulator-acceleration) · [SDK Terms](https://developer.android.com/studio/terms).
- **Bliss OS:** public image releases are paused; older builds lack updates/support. VM guide reports reduced performance and missing display drivers. Exact image rights unresolved. [Status](https://blissos.org/status.html) · [VM guidance](https://docs.blissos.org/installation/install-in-a-virtual-machine/) · [Licensing](https://docs.blissos.org/legal/licensing/).
- **Android-x86:** stable 8.1-r6 dates to 2021-06-23; current security cadence not established. [Release](https://www.android-x86.org/releases/releasenote-8-1-r6) · [Source](https://www.android-x86.org/source).
- **QEMU:** Windows WHPX backend support does not supply an Android guest. [WHPX](https://www.qemu.org/docs/master/system/whpx.html) · [License](https://www.qemu.org/docs/master/about/license.html).
- **EasyDroid crosvm + WHPX research candidate:** upstream documents Windows 10/11 x64, WebView2 and WHPX prerequisites, and reports an AOSP 12 desktop boot. ANGLE/OpenGL ES is described; hardware Vulkan WSI, some game rendering, orientation and audio latency remain known limitations. The AOSP image set is maintained separately by WindyAOSP and is reported at about 8.17 GB. First-party source is GPL-3.0-or-later; image provenance, full component licensing and guest security updates remain unresolved. Proprietary libhoudini/libndk are not redistributed by upstream. [EasyDroid](https://github.com/Windy-Studio-Dev/EasyDroid) · [WindyAOSP](https://github.com/Windy-Studio-Dev/WindyAOSP).
- **Release evidence (rechecked 2027-01-02):** the public EasyDroid releases page lists v0.2.0-alpha, released 2026-12-27, with a 321.44 MiB Windows installer and a published SHA-256. This is upstream release metadata, not an artifact downloaded or verified by Android Desktop Lite. The release notes describe crosvm/WHPX and an embedded crosvm runtime. However, the current upstream `LICENSES/THIRD-PARTY-NOTICES.md` still says a QEMU binary is included, while `docs/licensing.md` says QEMU is built separately and crosvm is planned. This documentation conflict is unresolved; do not infer the exact contents of the release installer or its redistribution obligations from either page alone. The release page also lists known ARM-translation, x86_32 ABI, recents and key-mapping limitations. [Releases](https://github.com/Windy-Studio-Dev/EasyDroid/releases) · [Third-party notices](https://github.com/Windy-Studio-Dev/EasyDroid/blob/main/LICENSES/THIRD-PARTY-NOTICES.md) · [Licensing](https://github.com/Windy-Studio-Dev/EasyDroid/blob/main/docs/licensing.md).

## Host evidence and limits

The managed environment previously reported Windows 10+, x64, a recognized 12th-generation Intel Core CPU and 16.87 GB memory. Firmware virtualization and WHPX state could not be read. This is not evidence about the user's PC.

No image or runtime was downloaded or installed, no terms were accepted, and no guest was launched. Boot, graphics, input, app compatibility, persistence, performance and security remain untested.

## Decision and next gate

Keep selection open. EasyDroid is a research candidate only. Do not download, install, bundle or redistribute it in this patch. Resolve the upstream release/component inventory discrepancy, pin the backend and image, verify hashes, complete license/provenance and security-update review, and obtain explicit owner approval before a user-controlled POC.


## Release metadata precision addendum — 2027-01-02

The upstream v0.2.0-alpha release page publishes the Windows x64 installer name `EasyDroid_0.2.0-alpha_x64-setup.exe`, size 321.44 MiB, and SHA-256 `D3A131488BA5F81E9581B9060D8CDEE7690D9C5F6E517D35739A1E74C5C23CA0`. This digest is copied from upstream release metadata only; the installer was not downloaded and the digest was not independently recomputed.

The same release notes report the embedded crosvm runtime and a gfxstream/ANGLE concurrency fix, with an upstream 18/18 soak claim. They also list unresolved recents/QuickStep, ARM Houdini startup, x86_32 ABI, package verification and key-mapping limitations. These remain upstream claims and limitations, not Android Desktop Lite test results.

The release metadata narrows the discrepancy but does not fully resolve it: the current README says the `qemu/` directory is historical and not part of the crosvm build, while the current third-party notices describe a QEMU binary as included. Until the exact tagged installer build inventory or upstream clarification is available, redistribution remains blocked. Candidate state remains `unreviewed` / `not-evaluated`; no download, installation, launch, host setting change or terms acceptance occurred. Patch 018 remains NOT RUN.


## Patch 057 — upstream inventory clarification (2027-01-02)

A fresh review of the current upstream README and v0.2.0-alpha release notes narrows, but does not eliminate, the component-inventory uncertainty:

- The current README explicitly says the repository's `qemu/` directory contains historical patches and is not part of the current crosvm build.
- The README describes crosvm as the current Windows WHPX backend and says the AOSP image set is separate, maintained by WindyAOSP, and fetched by the installer from its manifest with per-file size and SHA-256 checks.
- The v0.2.0-alpha release notes say the Windows installer contains the crosvm runtime and that AOSP 12 images are fetched by manifest.
- The third-party notices still document QEMU obligations for builds that distribute QEMU. This is a source-tree notice, not proof that the v0.2.0-alpha installer contains a QEMU binary.

Therefore the previous wording should not treat the README and notices as direct contradictory proof about the installer. The exact tagged installer inventory remains unverified because the installer and its packaged file list were not downloaded or inspected. The published installer digest remains upstream metadata only. WindyAOSP's exact manifest, all image digests, license/provenance and security-update cadence are still unverified. Candidate state remains unreviewed/not-evaluated; no download, installation, launch, host change or terms acceptance occurred. Patch 018 remains NOT RUN.

Sources checked 2027-01-02: [EasyDroid README](https://github.com/Windy-Studio-Dev/EasyDroid) and [v0.2.0-alpha release](https://github.com/Windy-Studio-Dev/EasyDroid/releases).
