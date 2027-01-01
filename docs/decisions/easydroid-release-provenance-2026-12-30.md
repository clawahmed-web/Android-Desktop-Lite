# EasyDroid release provenance check — 2026-12-30 11:14 Africa/Cairo

## Repository identity
GitHub REST metadata for `Windy-Studio-Dev/EasyDroid` identifies repository ID `1474285512`, owner type Organization, public, GPL-3.0, default branch `main`.

GitHub REST metadata for the README clone target `Windy-Xiaofei/EasyDroid` returns `301 Moved Permanently` to repository ID `1474285512`. This resolves the earlier owner/path discrepancy as a redirect to the same repository, not evidence of a separate project.

## Release evidence
The repository's releases endpoint currently lists `v0.2.0-alpha`, published 2026-12-27. Release metadata:
- Release ID: `499251153`
- Prerelease: true
- Draft: false
- Immutable: false
- Tag target commit resolved by GitHub: `38a290647173bec01b5f9cda5d05c59bd1ad8fe9`
- Windows installer: `EasyDroid_0.2.0-alpha_x64-setup.exe`
- Asset size: 337,052,081 bytes
- GitHub asset digest: `sha256:d3a131488ba5f81e9581b9060d8cdee7690d9c5f6e517d35739a1e74c5c23ca0`
- Download count at lookup: 5

The tag object is annotated and resolves to the commit above. The release is explicitly a prerelease and `immutable=false`; it must not be treated as an immutable production pin. The asset digest is GitHub release metadata, not a locally downloaded and independently rehashed artifact.

## Maintainer-reported limitations in the release notes
The v0.2.0-alpha notes describe fixes for window embedding, mouse capture and a gfxstream/ANGLE concurrency crash, plus key mapping and resolution presets. The same notes list unresolved recents/QuickStep compatibility, ARM translation startup, x86_32 ABI, an app install verification failure, and a still-list-based key editor. These are upstream maintainer claims, not independent tests by Android Desktop Lite.

## Decision
This improves provenance confidence and gives a concrete candidate revision and asset digest, but does **not** approve selection or installation. It remains an alpha release, mutable, and its licensing, guest-image manifest and target-host behavior still require review. No installer or guest image was downloaded; no terms were accepted; no host configuration was changed; no guest was launched.

Keep Patch 018 NOT RUN and Patch 021 provider BLOCKED pending explicit user approval and the remaining evidence gates.

## Sources
- Repository metadata: https://api.github.com/repos/Windy-Studio-Dev/EasyDroid
- Redirect check: https://api.github.com/repos/Windy-Xiaofei/EasyDroid
- Release: https://github.com/Windy-Studio-Dev/EasyDroid/releases/tag/v0.2.0-alpha
- Tag commit: https://github.com/Windy-Studio-Dev/EasyDroid/commit/38a290647173bec01b5f9cda5d05c59bd1ad8fe9
