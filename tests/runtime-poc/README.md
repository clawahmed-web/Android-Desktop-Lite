# Runtime proof-of-concept test plan

## Purpose and boundaries

Use this plan to compare real guest boot feasibility before selecting a product runtime. A successful emulator or VM test proves only that one guest booted on one host. It does not prove consumer redistribution rights, broad app compatibility, anti-cheat compatibility, or production readiness.

This plan does not install software, download an image, enable Windows features, modify firmware, or accept a license. The user performs any chosen installation and accepts the relevant terms personally. Stop if the license or image provenance is unclear.

## Candidate paths

### A. Official Android Emulator reference

1. Read the current Android Emulator system requirements and Windows acceleration documentation.
2. Confirm the test host is 64-bit Windows and has at least the documented memory and disk baseline.
3. If the user chooses this path, the user downloads the official Android tools and accepts their license directly.
4. Record Android Studio, command-line tools, emulator, platform tools, system image API level, ABI, and AVD configuration versions. For an already installed SDK with a standard AOSP x86_64 AVD, use the [read-only reference check](../../docs/decisions/android-emulator-reference-check.md) for the package metadata.
5. Use Windows Hypervisor Platform where available. Record firmware VT-x/EPT/Unrestricted Guest or AMD virtualization/SVM state. Do not enable a feature or change firmware as part of this test.
6. Treat this as a development reference only. SDK terms restrict redistribution; do not approve bundling based on a successful boot.

### B. Bliss OS FOSS or Vanilla guest

1. Select a current official FOSS or Vanilla x86_64 image from the project's own release/download source.
2. Do not select a Gapps image for a product test. Do not assume FOSS/Vanilla means every driver, codec, or firmware component is redistributable.
3. Save the official source URL, release/version, publication date, and any published checksums or signature.
4. Compute a local SHA-256 for the downloaded file and compare it with the official value if one is published.
5. Inventory included licenses and proprietary redistributables before any shipping decision.
6. Follow the current VM instructions only as an evaluation. The project's VM documentation calls this path incomplete and warns that performance may be reduced.

### C. Android-x86 comparison guest

1. Use only the official Android-x86 project or its documented release mirror.
2. Record the release, Android version, date, architecture, source URL, checksum, and license files.
3. The currently listed latest stable image is Android 8.1-r6 from 2021. Treat it as a legacy compatibility comparison, not a production recommendation.
4. The r-x86 source branch is based on Android 11, but do not treat a source branch as a maintained, signed product image.

### D. QEMU backend

QEMU is a virtual-machine backend, not an Android guest. Record the exact QEMU build, Windows host path, accelerator used, license notices, and all linked components. The guest image has its own source and license review. Do not claim QEMU acceleration just because the process starts.

## Preparation record

Before running any guest, copy tests/runtime-poc/results/TEMPLATE.md to a private results location outside the repository. Record:

- Date and tester.
- Windows version/build and architecture.
- CPU model, logical processors, physical RAM, free disk, GPU and driver.
- Firmware virtualization, Hypervisor Present, WHPX state, and how each value was obtained.
- Candidate, source URL, version, image/API level, architecture, checksum, license evidence, and any unknown component.
- Exact commands and configuration used.
- Start/end time and whether the test was cold or warm.
- Sanitized logs and screenshots only. Do not commit user data, account credentials, app data, or proprietary images.

For Patch 018, follow the [live start and stop procedure](START_STOP.md) and fill in the lifecycle acceptance section in the private result record.

## Test sequence

1. Host gate: run tools/Get-HostCapabilities.ps1 and save the JSON privately. If virtualization state is unknown, classify acceleration as BLOCKED.
2. Provenance gate: verify source and checksum. If no trusted checksum/signature exists, record that and do not describe the artifact as verified.
3. License gate: confirm every image and required component has an acceptable evaluation license. If distribution rights are unclear, mark product redistribution BLOCKED.
4. Provision an isolated, disposable guest using the selected official instructions. Use a fresh test profile and no personal Google account or personal phone data.
5. Start the guest and record cold boot time. For an ADB-enabled guest, wait for the device and confirm Android reports boot complete. Record build fingerprint and guest ABI.
6. Check acceleration using the runtime's documented diagnostic. Record the selected backend and any software-rendering fallback. Do not infer GPU acceleration from a successful window launch.
7. Check display profile, orientation, mouse, keyboard, and basic text entry. Record each result separately.
8. Check guest network access and verify whether the test required internet. Do not open host-control ports.
9. Create one harmless marker file in guest test storage, shut down cleanly, restart, and verify the marker persists.
10. Stop the guest, confirm processes exit, and record idle and peak memory/CPU observations.
11. Remove the disposable guest only after confirming no user data was placed inside it. Keep the test record and artifact provenance, not the image.

## Result labels

- PASS — the exact observation met the stated criterion on the recorded host.
- FAIL — the criterion was tested and did not pass.
- BLOCKED — a prerequisite, permission, license, or host capability prevented the test.
- NOT RUN — no attempt was made.

Never turn BLOCKED or NOT RUN into PASS. A product runtime is not selected by this plan; the decision requires license, update, security, compatibility, and performance review.

## Stop conditions

Stop that candidate and record the reason if:
- the source or license cannot be verified;
- it requires accepting terms on the user's behalf;
- it requires changing firmware, enabling a Windows feature, installing a driver, or opening a host service without user control;
- the image includes proprietary components without redistribution permission;
- the guest cannot reach a stable boot-ready state;
- a guest bridge exposes unauthenticated host control;
- the candidate depends on bypassing app integrity or anti-cheat;
- it has no credible security update path for the intended product.

## Primary references

- Android Emulator requirements: https://developer.android.com/studio/run/emulator
- Android Emulator Windows acceleration: https://developer.android.com/studio/run/emulator-acceleration
- Android SDK terms: https://developer.android.com/studio/terms
- Bliss OS licensing: https://blissos.org/licensing.html
- Bliss OS VM evaluation guidance: https://docs.blissos.org/installation/install-in-a-virtual-machine/
- Android-x86 release history: https://www.android-x86.org/changelog
- QEMU license: https://www.qemu.org/docs/master/about/license.html
- QEMU system invocation: https://www.qemu.org/docs/master/system/invocation.html
