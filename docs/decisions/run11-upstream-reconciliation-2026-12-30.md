# Run 11 upstream reconciliation — 2026-12-30 21:07 +02:00

## Current public source
The current EasyDroid repository surfaced by GitHub search is:
- https://github.com/Windy-Studio-Dev/EasyDroid
- README states crosvm with WHPX on Windows, AOSP 12, ANGLE, and that the AOSP images are built and published separately from the EasyDroid application repository.
- README identifies the image source as WindyAOSP and says the installer is intended to consume a manifest containing per-file size and SHA-256.
- README explicitly states libhoudini/libndk are proprietary and are not redistributed by EasyDroid.

## Evidence correction
Earlier notes in this branch identify a WindyDroid v0.1.0 release and two translation-layer archives. That is not sufficient to establish that those archives are the current official WindyAOSP guest-image set or that redistribution is authorized. Keep that release evidence separate; do not silently equate WindyDroid with the WindyAOSP image source.

## Gate status
- Current official EasyDroid repository identity: identified.
- Exact WindyAOSP manifest contents: not retrieved in this run.
- Per-image manifest hashes and local recomputation: not verified.
- Guest image licensing and redistribution authorization: unresolved.
- Windows WHPX host evidence: not available.
- Guest boot/persistence: not run.

## Resume
1. Inspect the exact WindyAOSP repository and release links from the current EasyDroid README.
2. Retrieve manifest text without downloading guest images.
3. Compare every image entry, size, and digest to release metadata.
4. Resolve licenses for each bundled component separately.
5. Keep the fail-closed runtime gate closed until user authorization and target-host evidence exist.

No image archive was downloaded, no terms were accepted, no runtime was installed or launched, and no Windows settings were changed.
