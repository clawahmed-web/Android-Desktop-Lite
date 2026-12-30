# Runtime evidence reconciliation — 2026-12-31 01:13 Africa/Cairo

## Repository state
- PR #8 (Patch 022 evidence matrix), PR #7 (EasyDroid research), and PR #6 (fail-closed runtime evidence gate) are open and stacked. Do not merge independently.
- PR #6's Windows PowerShell 5.1/7 workflow passed on exact source/test SHA `6472b77131d347874126bed155e8dfc370085bf1`, according to its PR evidence. This is evidence-gate CI only, not guest boot.
- The fetched `PROGRESS.md` describes main's verified history and says 19/200 patches complete; it does not prove that this work branch has the same head.
- `NEXT_PATCH.md` keeps Patch 018 live guest acceptance NOT RUN and Patch 021 production provider BLOCKED.

## Provenance and safety
- Keep host application, guest image source, device-tree source, and proprietary translation components as separate license/provenance subjects.
- Do not treat archive SHA-256 metadata as hashes of extracted guest images.
- No image was downloaded, no license terms accepted, no host settings changed, and no guest launched in this run.

## Resume
1. Fetch PR #8's exact head/base SHAs and changed files.
2. Verify canonical repository redirects and obtain the manifest from the image release source identified by the current EasyDroid README.
3. Compare manifest file sizes and digests to release metadata; do not infer missing per-image hashes.
4. Resolve redistribution rights for each bundled component before any acquisition or installation.
5. Keep Patch 018 NOT RUN and Patch 021 BLOCKED until a specific approved guest/backend and intended Windows host are available.

No runtime or installer was executed.
