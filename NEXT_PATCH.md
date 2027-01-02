## Next checkpoint — Patch 055

Current branch: `work/patch-055-easydroid-candidate-evidence-20270102`.
Base: Patch 054 head `91673c2012985ba2e54c67faae7c2283359769ce`.

Patch 055 adds EasyDroid crosvm + WHPX as an unapproved research candidate. It records the upstream AOSP 12 desktop claim, Windows prerequisites, ANGLE/OpenGL ES path, known limitations, separate WindyAOSP image provenance, and unresolved licensing/security questions.

Verification: run the Windows PowerShell 5.1 / PowerShell 7 matrix on the exact final branch SHA and inspect both logs. This research patch does not satisfy Patch 018 and does not prove a real Android desktop runtime.

Next: reconcile image manifest, hashes, full licenses and guest security update cadence. Do not download, install, select or launch a guest, accept terms, or alter Windows settings without explicit owner approval. Do not merge PRs or modify main directly.


## Patch 056 — current upstream provenance recheck
- Latest upstream EasyDroid README rechecked on 2027-01-02. AOSP 12 desktop is now described upstream as stable, while A17/Flounder remains in first-boot bring-up and installer hooks remain unimplemented.
- Keep EasyDroid unreviewed/not-evaluated. Patch 056 must audit exact WindyDroid release metadata, manifest SHA-256 values, full component notices, image provenance, and security-update cadence. Do not download or launch images without explicit owner approval.
- Evidence addendum committed in handoff at `e9c8bc65890a9709b01a0bd359f643371806df78`.


## Patch 056 — release and component-notice reconciliation (2027-01-02)
- Rechecked the public EasyDroid v0.2.0-alpha release (published 2026-12-27). Its release notes describe crosvm/WHPX and a 321.44 MiB installer with a published SHA-256; this metadata was not downloaded or independently verified.
- Found an upstream documentation conflict: the current THIRD-PARTY-NOTICES says a QEMU binary is included, while docs/licensing.md says QEMU is built separately and crosvm is planned. Do not infer release contents or redistribution obligations until upstream clarifies the exact tagged release inventory.
- Updated docs/decisions/runtime-comparison.md. EasyDroid remains unreviewed/not-evaluated and unselected. No guest or installer was downloaded or launched; Patch 018 remains NOT RUN.
- Next: inspect the v0.2.0-alpha tag's build/installer manifest and exact component list, then the separate WindyAOSP release manifest and image hashes. Resolve license/security-update evidence before proposing any host-side POC.


## Patch 057 — upstream inventory clarification (2027-01-02)

The current EasyDroid README says the qemu/ directory is historical and excluded from the current crosvm build; v0.2.0-alpha notes say the installer embeds crosvm and fetches AOSP images from WindyAOSP manifest. Third-party notices cover QEMU obligations for builds that distribute QEMU, but do not establish that this installer contains a QEMU binary. Exact installer inventory remains unverified. See docs/decisions/runtime-comparison.md. Candidate remains unreviewed/not-evaluated; no artifact downloaded or launched; Patch 018 remains NOT RUN.

## Patch 057 resume — exact upstream installer inventory

Patch 056 refined EasyDroid v0.2.0-alpha release metadata. Upstream publishes installer SHA-256 `D3A131488BA5F81E9581B9060D8CDEE7690D9C5F6E517D35739A1E74C5C23CA0`; it has not been independently verified because the installer was not downloaded. README says QEMU source is historical/not built, while third-party notices still mention an included QEMU binary. Resolve exact tag/build contents and redistribution obligations before selection. Then inspect WindyAOSP manifest, every image digest, licenses and security cadence. Keep candidate unreviewed/not-evaluated; no guest acquisition or host changes without explicit owner approval. Patch 018 remains NOT RUN.
