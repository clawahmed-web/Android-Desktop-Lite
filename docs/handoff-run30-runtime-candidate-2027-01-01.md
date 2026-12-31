# Android Desktop Lite — Run 30 handoff
Date: 2027-01-01 (Africa/Cairo)

## GitHub state checked
- PR #8 is open, unmerged and mergeable.
- Base: work/patch-022-runtime-candidate-review-20261230 at bb8d68adbd619f6239a37d9d5acd5bd71c16b57d.
- Head: work/patch-022-easydroid-evidence-checklist-20261230 at 283baf45260a89d8fca9bb1b88ed94b3cd596c36.
- No pull_request workflow runs or combined status checks were returned for this exact PR head.
- Existing Patch 021 Windows PowerShell evidence is separate from PR #8 and must not be attributed to it.

## New upstream public evidence checked 2027-01-01
- Official EasyDroid releases list v0.2.0-alpha, published 2026-12-27, tag commit 38a290647173bec01b5f9cda5d05c59bd1ad8fe9.
- The release reports fixes to embedded-window startup, global mouse capture, a gfxstream host-GL concurrency crash, keyboard mapping and resolution presets.
- Upstream release notes report easydroid-smoke soak 18/18 PASS and two crosvm/APK soak rounds; these are maintainer claims, not Android Desktop Lite tests.
- The same release still lists QuickStep/recents incompatibility, ARM translation startup failure, missing x86_32 ABI, an app verification-install failure and a non-drag visual key editor.
- The installer is a prerelease and not immutable. GitHub-published installer SHA-256 is D3A131488BA5F81E9581B9060D8CDEE7690D9C5F6E517D35739A1E74C5C23CA0; this is metadata, not a locally recomputed hash.

## Decision
The candidate is more mature than v0.1.0-alpha but is not approved. No installer or guest image was downloaded. No license terms were accepted, no Windows settings changed and no guest launched. Keep Patch 018 NOT RUN and Patch 021 production provider BLOCKED until exact image manifest, per-component redistribution rights, intended-host evidence and explicit authorization are available.

## Resume
1. Retrieve the exact current image manifest and asset metadata from the official source.
2. Resolve proprietary ARM translation redistribution rights independently from the first-party GPL license.
3. Run the existing Windows PowerShell matrix on the exact project PR head/branch when a matching workflow is available.
4. Only after authorization and evidence gates, perform reversible guest start/readiness/stop/persistence tests.

No source behavior or tests were changed or run in this handoff.
