# Patch 055 — EasyDroid candidate evidence handoff (2027-01-02)

- Branch: `work/patch-055-easydroid-candidate-evidence-20270102`
- Base: Patch 054 head `91673c2012985ba2e54c67faae7c2283359769ce`.
- Scope: read-only research and inventory/test alignment; no runtime downloaded, installed, launched or selected.
- EasyDroid upstream status dated 2026-12-27 reports crosvm + WHPX reaching an AOSP 12 desktop and describes ANGLE/OpenGL ES. Known limitations include app/game rendering, orientation and audio latency.
- AOSP images are maintained separately by WindyAOSP, about 8.17 GB in the upstream description. Exact release and hashes are not pinned. Proprietary libhoudini/libndk are not redistributed by upstream.
- First-party EasyDroid source is GPL-3.0-or-later. Guest image provenance, full component licenses, security update cadence and redistribution rights remain unresolved.
- Inventory marks the candidate unreviewed and not-evaluated. It is not selected or approved.
- Regression test now requires five entries and protects the unapproved state.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI is required. No local PowerShell execution is claimed.
- Patch 018 remains NOT RUN. No Windows boot setting changed and no owner approval was inferred.
- Next: verify image manifest/hash and licensing without downloading the guest; only then request explicit approval for a user-controlled POC.

## Exact-head verification reconciliation
- First run `53295661408` failed on an over-specific row-layout assertion in the new comparison regression; all seven existing suites passed in both interpreters.
- Corrected assertion commit: `2fe0322bced949b2f2931346d5c5358e56220246`.
- Exact-head run [53295865642](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53295865642) passed. Both Windows PowerShell 5.1 and PowerShell 7 passed all eight suites.
- This is candidate-inventory and synthetic host/lifecycle validation only. No Android guest boot or desktop integration is claimed; Patch 018 remains NOT RUN.


## Upstream recheck — 2027-01-02 15:07 Africa/Cairo

- Re-read the upstream EasyDroid README from `Windy-Studio-Dev/EasyDroid` on its current default branch.
- The upstream README now describes AOSP 12 + crosvm/WHPX desktop boot and real window output as stable, with keyboard/mouse, audio, configurable memory and userdata expansion. It reports an AOSP 12 soak result of 18/18 and a 134–144 second boot range; these are upstream-reported results, not tests run by Android Desktop Lite.
- The upstream README also reports an A17/Flounder image build with first-boot bring-up still in progress due to a host CPU instruction issue. Do not treat A17 as a usable guest.
- The installer remains design-only; download/NSIS hooks are not implemented. This matters because Android Desktop Lite must not assume an installer-ready provider.
- The earlier candidate note that treated AOSP 12 desktop boot as merely an initial candidate claim is now stale. Keep EasyDroid unreviewed/not-evaluated until the exact WindyDroid release, manifest, SHA-256 values, full third-party notices, image provenance, and security-update cadence are independently checked.
- No artifact was downloaded, installed, selected, or launched. No host settings changed. Patch 018 remains NOT RUN.
- Next patch should be a read-only provenance/license manifest audit; do not promote the candidate or request host changes based on upstream README claims alone.


## Patch 056 — release/component reconciliation (2027-01-02)
- Rechecked EasyDroid's public v0.2.0-alpha release dated 2026-12-27 and current licensing documentation.
- Release notes describe crosvm/WHPX; the third-party notices currently describe a QEMU binary as included, while docs/licensing.md describes QEMU as separately built and crosvm as planned. This conflict blocks any distribution/selection decision.
- Updated docs/decisions/runtime-comparison.md. No binary, installer or guest image was downloaded, installed or launched. No host settings changed; Patch 018 remains NOT RUN.
- Exact commit for the comparison update: 89bf3c813e99a195030169a3a71cc9ed494e1c33. Subsequent status/handoff commits will follow.
- Next: inspect the exact release tag's component/build manifests and WindyAOSP release manifest, hashes and licensing before any user-controlled POC.
