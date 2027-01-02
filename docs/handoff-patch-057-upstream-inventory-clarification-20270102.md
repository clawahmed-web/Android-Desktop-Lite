# Patch 057 handoff — upstream inventory clarification — 2027-01-02

- Repository: clawahmed-web/Android-Desktop-Lite
- Branch: `work/patch-055-easydroid-candidate-evidence-20270102`
- Previous verified code/test checkpoint: Patch 055 SHA `2fe0322bced949b2f2931346d5c5358e56220246`; Windows PowerShell 5.1 and PowerShell 7 matrix passed in run [53295865642](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53295865642).
- Patch 056 documentation checkpoint: `66033027937a67dc7aad272c19d3597f883d9256`; run [53296097233](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53296097233) completed successfully on that commit.
- Rechecked current upstream EasyDroid README and v0.2.0-alpha release notes on 2027-01-02.
- Clarification: upstream README says qemu/ is historical and not part of the current crosvm build. Release notes state that the installer embeds crosvm and fetches AOSP images from a separate WindyAOSP manifest. Third-party notices cover QEMU obligations for builds that distribute QEMU; they do not prove this installer includes a QEMU binary.
- Exact tagged installer inventory was not downloaded or inspected. The published SHA-256 is upstream metadata only and has not been independently verified.
- WindyAOSP manifest, all image hashes, provenance, full license inventory and security-update cadence remain unresolved.
- EasyDroid remains unreviewed/not-evaluated and unselected. No installer or guest image was downloaded, no terms accepted, no host setting changed, and no guest launched. Patch 018 remains NOT RUN.
- Files updated: `docs/decisions/runtime-comparison.md`, `NEXT_PATCH.md`, `PROGRESS.md`.
- Commits: decision `f1eae4f02b4104473d2f7f15eb8ceaebea6ddcce`; NEXT_PATCH `dcf6b07fd16d4d305f603d6c0dae62abd2900a24`; PROGRESS `945b23001b3c2b8a254ae66e9da5daeb9af07281`.
- Next: obtain exact release asset inventory from upstream without downloading the installer; inspect WindyAOSP release manifest and image hashes. Preserve owner approval gate before any artifact acquisition or host-side POC.
