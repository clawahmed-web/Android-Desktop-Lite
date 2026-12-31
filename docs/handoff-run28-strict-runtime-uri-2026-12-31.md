# Android Desktop Lite — Run 28 handoff

## GitHub baseline
- Base is PR #8 head `283baf45260a89d8fca9bb1b88ed94b3cd596c36` (open, unmerged).
- Work branch: `work/run28-strict-runtime-uri-validation-20261231`.
- Scope: runtime manifest URL validation only.

## Source changes
- `src/RuntimeManifest/RuntimeManifest.psm1`: HTTPS URL validation now rejects whitespace/control characters, malformed absolute URI forms, UserInfo and fragments, while requiring HTTPS and a non-empty host.
- `tests/RuntimeManifest.Tests.ps1`: added rejection cases for UserInfo, Fragment and malformed percent escape, plus an acceptance case for a well-formed HTTPS query string.

## Verification boundary
- Source and test commits were pushed through GitHub contents API.
- PowerShell is not installed in this execution environment; PowerShell 5.1/7 tests were not run.
- No exact-head CI run is available for this branch yet.
- No guest image was downloaded, no runtime selected, no host settings changed and no guest boot attempted.

## Resume
Run `tests/RuntimeManifest.Tests.ps1` under Windows PowerShell 5.1 and PowerShell 7. Inspect exact-head CI. Do not proceed to runtime selection until provenance and redistribution rights are resolved.

## Commit ledger
- URI validator source: `4b2335ac4ebf821b548fbe7d342a18d5113c5f3a`
- Regression tests: `56ae1c1635815fdef676a33e75f7c54c9af2aac3`
- Workflow definition: `e9c70395523571d150a01738debefba88f580390`
- No push or pull_request run was returned for the workflow-definition commit at the time of this handoff. The workflow is on this work branch, not main; do not claim a CI result.
