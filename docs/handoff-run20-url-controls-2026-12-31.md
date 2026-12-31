# Android Desktop Lite Run 20 handoff — 2026-12-31

## Scope
- Base: PR #8 exact head `283baf45260a89d8fca9bb1b88ed94b3cd596c36`.
- Work branch: `work/run20-manifest-url-control-20261231`.
- No guest image was downloaded, installed, or launched; no Windows settings were changed.

## Source changes
- `src/RuntimeManifest/RuntimeManifest.psm1`: reject whitespace and Unicode control characters before URI parsing for source, download, and license URLs.
- `tests/RuntimeManifest.Tests.ps1`: add leading-space, embedded-tab, and line-feed URL regressions.
- Module commit: `437752d3dcbb425ef2c2998aece083b5d0fe3725`.
- Test commit: `409c6cc23c1a9d0d94d7f65bf4e7e64b8b7fce33`.

## Verification boundary
- PowerShell 5.1 and PowerShell 7 tests were not executed in this run.
- Parent PR #8 has no exact-head workflow run; no CI pass is claimed for these changes.
- Runtime selection remains blocked by unresolved component-level redistribution evidence and target-host validation.

## Resume
1. Run the full RuntimeManifest test suite under Windows PowerShell 5.1 and PowerShell 7.
2. Verify all existing valid synthetic manifests remain accepted and the three new malformed URL cases are rejected.
3. Inspect exact-head Actions jobs before accepting the change.
4. Keep Patch 018 NOT RUN and the production provider blocked until guest provenance, licenses, host prerequisites, and explicit authorization are resolved.
