# Runtime feasibility review

**Reviewed:** 2026-12-06  
**Decision:** No runtime selected yet. Patch 001 gathers evidence and prepares a reproducible proof of concept; it does not install or bundle a guest.

## Candidates

| Candidate | Windows x64 and maturity | Licensing and distribution | Patch 001 assessment |
|---|---|---|---|
| Google Android Emulator | Official docs support 64-bit Windows 10 or higher and list 16 GB RAM and 16 GB disk as baseline recommendations. Windows acceleration is moving to Microsoft WHPX; Intel needs VT-x/EPT/Unrestricted Guest and firmware virtualization enabled. | SDK terms require acceptance and restrict copying, modification, and redistribution of SDK components except where separate open-source licenses apply. System images and Google APIs must be treated separately. Do not bundle or use as a consumer runtime until the exact intended use is cleared. | Best reference candidate for a user-controlled development proof of concept; not approved for product redistribution. WHPX status and actual launch performance remain unverified on this host. |
| Bliss OS / Android-Generic | Bliss documents x86/x86_64 guest builds and VM installation, but explicitly calls the VM procedure incomplete and recommends evaluation only because drivers and performance are limited. | AOSP and open-source trees have permissive components; Android-Generic is GPL-2.0. Bliss states public Gapps, native bridge, Widevine, and other proprietary pieces are not licensed for commercial shipping. Public FOSS/Vanilla builds may still contain proprietary firmware, drivers, codecs, or other redistributables, so each image needs an inventory and license review. | Worth a controlled guest-boot experiment only after image provenance and component licenses are reviewed. Not a drop-in production runtime. |
| Android-x86 | Source says Android-x86 images can run on QEMU or VirtualBox. Its r-x86 source branch is based on Android 11, while the latest stable release listed on the official site is Android 8.1-r6 from 2021. | Project states Apache Public License 2.0 for the project with some GPL components; individual dependencies still need review. | Useful compatibility reference, but release age and maintenance/security-update path make it a weak production base without substantial maintenance. |
| QEMU | Open-source system emulator with documented Windows host behavior. QEMU is a virtual machine/emulator backend, not an Android image or complete Android product. | QEMU is GPLv2; exact build and linked components must be inventoried and distribution obligations followed. | Candidate backend for an independently licensed Android guest; must prove acceleration, graphics, input, and stability on Windows. |

## Current host evidence

- Windows reports version 10.0.26200, x64.
- CPU registry reports 12th Gen Intel Core i5-12450HX with 12 logical processors.
- Windows memory API reports 16,873,545,728 bytes physical memory.
- Android tools adb, emulator, sdkmanager, and avdmanager were not found on PATH.
- Firmware virtualization, hypervisor presence, WHPX state, and GPU model could not be queried in this managed environment. The WHPX feature query reports that elevation is required; CIM queries are blocked.
- Therefore no runtime launch, graphics acceleration, game compatibility, or performance conclusion has been measured.

## Decision and next gate

Keep the runtime behind an adapter and do not download, install, or bundle an image automatically. Patch 002 prepared a reproducible user-controlled Android Emulator reference test and a Bliss/Android-x86 guest test plan; the actual guest proof of concept remains NOT RUN because no SDK or image is installed and host virtualization state is unknown. The user must accept any SDK terms directly; the project must not accept on their behalf. Patch 003 now tracks four candidates in runtime-components.json, but none is approved for redistribution and exact artifact versions remain unpinned. Patch 004 adds a local-only checksum verifier. Do not begin runtime integration until a legal, maintained candidate passes a real host proof of concept; otherwise record the blocker.

## Primary sources

- [Android Emulator requirements and setup](https://developer.android.com/studio/run/emulator)
- [Android Emulator hardware acceleration and WHPX](https://developer.android.com/studio/run/emulator-acceleration)
- [Android Studio SDK terms](https://developer.android.com/studio/terms)
- [Bliss OS licensing](https://blissos.org/licensing.html)
- [Bliss OS virtual machine guidance](https://docs.blissos.org/installation/install-in-a-virtual-machine/)
- [Android-x86 project and license](https://www.android-x86.org/)
- [Android-x86 source branches](https://www.android-x86.org/source)
- [Android-x86 release history](https://www.android-x86.org/changelog)
- [QEMU license](https://www.qemu.org/docs/master/about/license.html)
- [QEMU invocation documentation](https://www.qemu.org/docs/master/system/invocation.html)
- [AOSP licensing FAQ](https://source.android.com/docs/setup/about/faqs)