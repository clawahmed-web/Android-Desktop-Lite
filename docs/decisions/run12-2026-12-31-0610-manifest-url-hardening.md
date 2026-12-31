# Run 12 — runtime manifest URL hardening — 2026-12-31 06:10 Cairo

## Baseline
- Branch created from PR #8 exact head `283baf45260a89d8fca9bb1b88ed94b3cd596c36`.
- PR #8 and its stacked PRs remain open.
- Patch 018 guest acceptance remains NOT RUN; Patch 021 production provider remains BLOCKED.

## Source changes
- `src/RuntimeManifest/RuntimeManifest.psm1`: manifest HTTPS URL validation now rejects URL user-info credentials and fragments for source, download and license URLs.
- `tests/RuntimeManifest.Tests.ps1`: added synthetic regression cases for credential-bearing source/license URLs and fragment-bearing download URLs.

This is metadata validation only. It does not fetch URLs, acquire images, approve licenses, or start a runtime.

## Verification
No PowerShell executable was available through this GitHub-only operation; the updated tests were not run. No CI run has yet been confirmed for the final SHA.

## Resume
Run the RuntimeManifest test on Windows PowerShell 5.1 and PowerShell 7, then inspect exact-head CI. Keep runtime selection deferred until a specific guest/backend pair, provenance, licensing, host prerequisites and user approval are all established.
