# Runtime provenance audit checkpoint — 2026-12-30 11:14 Africa/Cairo

## Current public lookup
The current public GitHub result resolves to `Windy-Studio-Dev/EasyDroid`. Its README still gives a clone command naming `Windy-Xiaofei/EasyDroid`, while describing crosvm/WHPX as the active Windows virtualization path and `qemu/` as historical patches. This is a provenance discrepancy; do not infer a canonical immutable release or redirect history from the page title alone.

Public source: https://github.com/Windy-Studio-Dev/EasyDroid

The README's current maintainer-reported state describes AOSP 12, ANGLE, gfxstream, a large image set, and known compatibility/orientation/audio limitations. These claims have not been independently validated on the intended Windows host.

## Decision
No candidate is approved. No release/image was downloaded, no terms accepted, no source copied, and no host setting changed. Keep Patch 018 NOT RUN and Patch 021 provider BLOCKED.

## Next evidence required
1. Query GitHub repository metadata and immutable tags/releases for the surfaced owner and the README clone target; establish whether the latter redirects or is a distinct repository.
2. Pin an immutable source revision and official guest manifest with per-file SHA-256.
3. Review first-party, guest-image, graphics, translation and third-party licensing separately.
4. Collect read-only host WHPX/firmware and graphics observations on the intended Windows device.
5. Obtain explicit user approval for the exact candidate before any acquisition or guest launch.

This is documentation-only. No runtime or guest test is claimed.
