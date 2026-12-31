# WinDroid 0.7.9 source comparison — 2026-12-30

## Current public lookup
GitHub Releases for WindySha/WinDroid lists WinDroid 0.7.9, released 2026-12-30, with release commit prefix 8e37e77:
https://github.com/WindySha/WinDroid/releases

The release notes describe an Android-hosted Windows environment: Windows starts on Android 12 with Linux 4.14; the app includes Windows app installation, file transfer, GPU and refresh-rate settings, and Windows image updates.

## Product boundary
WinDroid is not evidence for this project's required architecture. Android Desktop Lite requires a real Android guest/runtime hosted by Windows, not Windows running as a guest on Android. Therefore WinDroid 0.7.9 is not a replacement candidate for EasyDroid/crosvm/WHPX and does not resolve Patch 018 or Patch 021.

## Existing candidate blockers remain
- EasyDroid's current public README identifies crosvm/WHPX and a separate WindyAOSP image source.
- WindyDroid v0.1.0 provenance does not by itself prove the exact guest image manifest or local image hashes.
- The Houdini/libndk redistribution conflict remains unresolved.
- No guest is approved, downloaded, installed, or launched.

## Verification boundary
This is a public-source architecture comparison only. No release asset was downloaded, no hash was recomputed, no license approval was inferred, and no Windows host or Android guest was tested.

## Resume
Continue with the EasyDroid-linked WindyAOSP manifest and licensing evidence. Keep the runtime selection gate closed until image provenance, per-file hashes, redistribution rights, host virtualization evidence, and explicit user approval are all present.
