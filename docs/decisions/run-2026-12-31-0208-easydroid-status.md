# EasyDroid upstream status — 2026-12-31 02:08 Africa/Cairo

## New public-source observation

The current public EasyDroid README was checked on 2026-12-31. It now reports (status dated 2026-12-27) that crosvm + WHPX can boot the AOSP 12 guest to the desktop with real rendered output, and that an experimental branch reached BOOT_COMPLETED.

The same README lists unresolved issues: a Cromite-triggered crosvm crash, blank output in some games, portrait rotation, audio latency, unfinished Material 3 settings work, and an unfinished installer downloader.

This is a material upstream progress update compared with earlier candidate notes, but it is not evidence that this repository has a runnable guest on the intended Windows host. The experimental-branch statement is upstream self-report, not an independently reproduced test in this project.

## Architecture and provenance

- Host application: EasyDroid (Tauri/Rust/TypeScript).
- Virtualization: crosvm with WHPX on Windows.
- Guest basis: AOSP 12.
- Image source: the README points to a separate WindyAOSP releases repository, built from WindyDroid device-tree sources.
- Images are not carried in the EasyDroid source repository; the installer design expects a manifest with per-file size and SHA-256.
- README states libhoudini/libndk are proprietary and are not redistributed by EasyDroid.

## Decision

Keep Patch 018 live guest acceptance NOT RUN and Patch 021 production provider BLOCKED. Do not infer permission to download, accept terms, redistribute, or install any image from the upstream boot report. Before reconsidering selection, pin the exact guest release and manifest, verify every downloaded file hash locally after user authorization, and resolve all third-party redistribution terms separately.

## Next evidence needed

1. Pin a stable/immutable WindyAOSP release and its exact manifest revision.
2. Verify each image file's size and SHA-256 against the pinned manifest.
3. Resolve the proprietary ARM translation component provenance and redistribution rights.
4. Verify WHPX/virtualization and graphics on the intended Windows host.
5. Only after explicit authorization, perform the reversible start/readiness/stop/cleanup test in Patch 018.

No image was downloaded, no license terms were accepted, no host settings were changed, and no guest was launched in this run.
