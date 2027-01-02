## Next checkpoint — Patch 055

Current branch: `work/patch-055-easydroid-candidate-evidence-20270102`.
Base: Patch 054 head `91673c2012985ba2e54c67faae7c2283359769ce`.

Patch 055 adds EasyDroid crosvm + WHPX as an unapproved research candidate. It records the upstream AOSP 12 desktop claim, Windows prerequisites, ANGLE/OpenGL ES path, known limitations, separate WindyAOSP image provenance, and unresolved licensing/security questions.

Verification: run the Windows PowerShell 5.1 / PowerShell 7 matrix on the exact final branch SHA and inspect both logs. This research patch does not satisfy Patch 018 and does not prove a real Android desktop runtime.

Next: reconcile image manifest, hashes, full licenses and guest security update cadence. Do not download, install, select or launch a guest, accept terms, or alter Windows settings without explicit owner approval. Do not merge PRs or modify main directly.


## Patch 058 — exact release digest evidence regression (2027-01-02)
- Branch: work/patch-058-easydroid-release-evidence-20270102.
- Adds a regression that pins the upstream-published v0.2.0-alpha installer SHA-256 as metadata only and requires explicit wording that it was not independently recomputed and the installer was not downloaded.
- Test commit: c13b1d6e23f96441d102a8804c8925515ef1155a.
- CI is pending on the exact PR head. Do not treat the upstream digest as verified locally.
- EasyDroid remains unreviewed/not-evaluated. No guest/image/installer acquisition, launch, host change or terms acceptance. Patch 018 remains NOT RUN.
- Next: inspect exact-head PowerShell matrix logs, then continue manifest/license/security cadence review without downloading artifacts.

- Patch 058 follow-up `c8552f5904ed6eb01a233583b3ffb467215158d7` records the upstream digest in runtime-comparison.md with explicit not-downloaded/not-independently-recomputed caveats. Verify CI on the new PR head before proceeding.
