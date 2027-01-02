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
