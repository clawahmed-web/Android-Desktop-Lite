# Run 17 handoff — Runtime URL validation — 2026-12-31

## Source changes
- `src/RuntimeManifest/RuntimeManifest.psm1`: reject leading/trailing and embedded whitespace/control characters before URI parsing.
- `tests/RuntimeManifest.Tests.ps1`: add leading-whitespace and embedded-whitespace regression cases.
- Implementation commit: `48e131d19be715da03d8e3761178a692e17bd1b5`.
- Test commit: `98a85ef58e03a310cb9e1317a6d08356821564e3`.

## Verification
- Push workflow lookup for the test commit returned no runs at handoff time.
- PowerShell 5.1 and 7 were not run in this execution.
- No runtime/image was downloaded, installed, or launched; no host settings changed.

## Resume
1. Run `tests/RuntimeManifest.Tests.ps1` on Windows PowerShell 5.1 and PowerShell 7.
2. Confirm URL whitespace cases fail closed and existing valid HTTPS examples pass.
3. Inspect exact-SHA workflow results before proceeding.
4. Keep guest selection blocked pending image provenance, license/redistribution approvals, and target-host evidence.

PR #8 remains open and unmerged.
