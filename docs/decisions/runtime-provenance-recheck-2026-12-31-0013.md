# Runtime provenance recheck — 2026-12-31 00:13 UTC

## Current public-source finding
The current EasyDroid repository README identifies:
- EasyDroid as the crosvm/WHPX Windows host application.
- WindyAOSP as the separate repository/release location for AOSP guest images.
- WindyDroid as the device-tree/source used to build those images.
- Guest image acquisition through a manifest with per-file size and SHA-256.
- libhoudini/libndk as proprietary components that EasyDroid says it does not redistribute.

Source checked this run: https://github.com/Windy-Studio-Dev/EasyDroid (README result dated/current at lookup). The README's example clone URL names Windy-Xiaofei/EasyDroid while the surfaced repository is Windy-Studio-Dev/EasyDroid; resolve this identity/redirect detail before pinning a source.

## Correction to prior handoffs
Do not treat WindyDroid v0.1.0 as the canonical guest-image release solely because it was previously found. Current EasyDroid README distinguishes WindyAOSP image releases from the WindyDroid device tree. The earlier WindyAOSP URL redirect observation and repository-ID mapping require re-verification against GitHub's current canonical redirect and release assets.

## PR chain observed
- PR #8: runtime candidate evidence matrix, open.
- PR #7: EasyDroid candidate research, open.
- PR #6: fail-closed runtime evidence gate, open.
Do not merge these stacked PRs without explicit user approval. The PR #6 Windows matrix evidence is for its own exact source/test SHA only; it does not prove a guest boot or PR #8 acceptance.

## Safety and acceptance
No guest image or archive was downloaded. No SHA-256 was recomputed locally. No license terms were accepted, no host settings were changed, and no Android guest was installed or launched.

Patch 018 live guest acceptance remains NOT RUN. Patch 021 production provider remains BLOCKED.

## Resume
1. Verify the canonical EasyDroid URL and the current WindyAOSP repository/release redirect using GitHub repository metadata.
2. Fetch the exact manifest from the release source referenced by the current EasyDroid README.
3. Compare every manifest size/digest with the release asset metadata; do not infer archive digests are extracted image digests.
4. Review licenses separately for host code, guest images, and ARM translation components.
5. Keep runtime selection deferred until a specific guest/backend and intended Windows host are approved.
