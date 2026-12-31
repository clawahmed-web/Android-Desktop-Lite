# Runtime evidence reconciliation — 2026-12-31 05:09 Cairo

## Exact repository state
- PR #8 remains open at `283baf45260a89d8fca9bb1b88ed94b3cd596c36`, stacked on PR #7.
- PR #7 remains open at `bb8d68adbd619f6239a37d9d5acd5bd71c16b57`, stacked on PR #6.
- PR #6 remains open at `5649fb659314643556b94cf38afb325c175ebbe1`.
- This branch starts from the exact PR #8 head above.

## Current upstream facts
EasyDroid v0.2.0-alpha is the current visible release in the official Releases page, dated 2026-12-27, commit prefix 38a2906. The upstream README describes crosvm/WHPX on Windows, AOSP 12 guest images sourced separately from WindyAOSP, and a manifest with per-file size and SHA-256. The release notes list unresolved ARM translation, x86_32 ABI, recents and application-install limitations.
Sources:
- https://github.com/Windy-Studio-Dev/EasyDroid/releases
- https://github.com/Windy-Studio-Dev/EasyDroid

## Licensing and safety gates
- EasyDroid first-party source is GPL-3.0-or-later; third-party components retain their own terms.
- The upstream README says libhoudini/libndk are proprietary and not redistributed by EasyDroid.
- Do not infer permission to redistribute images or translation components from EasyDroid's source license.
- Do not download/install images, accept terms, change Windows virtualization/boot settings, or launch a guest without user authorization and verified host prerequisites.

## CI evidence
- PR #8 has no exact-head Actions run in the current run listing.
- PR #6 run 52615727039 completed/success on 5649fb659314643556b94cf38afb325c175ebbe1. This validates the evidence-gate tests only, not Android guest boot.
- No local hash verification, WHPX test, guest boot or persistence test was run.

## Next executable work
1. Retrieve and validate the official WindyAOSP manifest and immutable release identity.
2. Verify per-file digest metadata and licensing provenance before any acquisition.
3. Review the existing local artifact verifier and runtime adapter tests; add tests only where a concrete gap is found.
4. Keep Patch 018 NOT RUN and Patch 021 provider BLOCKED until an approved guest/backend and intended Windows host are available.
