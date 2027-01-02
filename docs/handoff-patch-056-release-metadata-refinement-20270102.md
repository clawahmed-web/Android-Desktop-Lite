# Patch 056 release metadata refinement handoff — 2027-01-02

- Repository: `clawahmed-web/Android-Desktop-Lite`.
- Branch: `work/patch-055-easydroid-candidate-evidence-20270102`.
- Decision update: `9863a0683c24c90812d32fd7b4cce2760ece4873`.
- Progress update: `adcfb98f0b6896a86e631ef107d0f1b4d26992bc`.
- Public upstream release: EasyDroid v0.2.0-alpha, dated 2026-12-27. Upstream publishes installer `EasyDroid_0.2.0-alpha_x64-setup.exe`, 321.44 MiB, SHA-256 `D3A131488BA5F81E9581B9060D8CDEE7690D9C5F6E517D35739A1E74C5C23CA0`. This is copied metadata only; no download or independent hash verification occurred.
- Release notes claim embedded crosvm and an 18/18 soak, and list recents/QuickStep, ARM Houdini startup, x86_32 ABI, package verification and key-mapping limitations. These are upstream claims, not local tests.
- README describes `qemu/` as historical/not used by crosvm; third-party notices still describe an included QEMU binary. Exact tagged installer inventory and redistribution obligations remain unresolved.
- Candidate remains unreviewed/not-evaluated and unselected. No installer or guest image downloaded, installed or launched; no Windows settings changed; no terms accepted. Patch 018 remains NOT RUN.
- Next: exact tagged build/installer inventory or upstream clarification; then WindyAOSP manifest, file hashes, licensing and security-update cadence.
- No PR merge and no main-branch modification.
