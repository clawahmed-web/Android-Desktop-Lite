# WindyDroid image release provenance — 2026-12-30 20:13 Africa/Cairo

## Repository identity
The GitHub API lookup of repository ID 1484774908 resolved it to:
- Canonical repository: Windy-Studio-Dev/WindyDroid
- Default branch: main
- Repository README blob: b2d9eb98f6dfcc901eaa2e982ef01254488e88f4
- Repository license badge and LICENSE identify Apache-2.0 for the repository's customization source.

The old URL Windy-Studio-Dev/WindyAOSP returned HTTP 301 to repository ID 1484774908. The destination is WindyDroid, not a repository currently named WindyAOSP. EasyDroid's README describes WindyAOSP as the image source; the resolved repository README explains the WindyDroid source/release relationship. Do not continue describing the old path as a distinct current repository.

## Release pin
GitHub Releases lists:
- Release: v0.1.0
- Release ID: 470953468
- Tag object resolves directly to commit: 9204cab55113192c547a39aa2f51fc294f95d534
- Published: 2026-12-06
- Prerelease: true
- Draft: false
- Immutable: false

The release is therefore a concrete tag/commit pin, but not an immutable release.

## GitHub-published asset metadata
| Asset | Size (bytes) | GitHub SHA-256 digest |
|---|---:|---|
| EasyDroid-aosp12-houdini.tar.xz | 556125688 | 06a44cbb92aaf393a568848f548a982da54f7768325d382fe62254bf6b75775f |
| EasyDroid-aosp12-libndk.tar.xz | 502766112 | 98015b9b058e26a90c412fb66b170c4648ea26223821ffcd070bf55e45b3d3b7 |
| SHA256SUMS | 195 | 1d9eb71bd9e8ee80be4fa994acc51bd6bf65b53974532ccb48fba54e52d306e6 |

These are GitHub API release-asset digests, not locally recomputed hashes. No asset was downloaded. The contents of the 195-byte SHA256SUMS asset were not retrieved, so individual extracted image hashes remain unknown.

## Important licensing conflict — BLOCKING
WindyDroid's README says the release bundles include the Intel houdini or Google libndk ARM translation layer and identifies the WindyDroid customization repository as Apache-2.0. EasyDroid's README says libhoudini/libndk are proprietary and are not redistributed by EasyDroid. These statements require direct component-level license/provenance resolution before either archive can be selected or redistributed. Apache-2.0 for WindyDroid's repository does not grant rights to proprietary translation binaries or all AOSP/third-party components.

## Runtime and compatibility boundary
WindyDroid's README describes an AOSP 12 x86_64 image, crosvm graphics integration and a BOOT_COMPLETED state in its described environment. This is maintainer documentation, not an independently reproduced boot on the intended Windows host. EasyDroid's README also reports unresolved compatibility and performance issues. No WHPX host check, guest boot, persistence test, or performance measurement was performed here.

## Resume
1. Retrieve and inspect the exact SHA256SUMS release asset contents without downloading the large image archives.
2. Map the listed checksums to all files in each archive; record individual image hashes and sizes.
3. Resolve the houdini/libndk redistribution contradiction with authoritative license/source evidence; otherwise exclude those variants.
4. Review AOSP, kernel, graphics, GApps and other third-party notices independently.
5. Keep runtime selection deferred, Patch 018 NOT RUN and Patch 021 provider BLOCKED until explicit user authorization and target-host evidence exist.
