# Run 18 handoff — Runtime URL control-character regression — 2026-12-31

## Exact source and test changes
- Branch base: `81bede55c69ca64e82490012851262b969c4e28a`.
- Added `tests/RuntimeManifest.UrlControl.Tests.ps1`.
- Test exercises the exported manifest validator using the existing synthetic example.
- Covers CR, LF, tab and DEL in each of sourceUrl, downloadUrl and licenseUrl, and confirms the valid synthetic manifest remains accepted.
- Test creation commit: `f0c62f22d24fda5b49c83a62476a8a18e62a7e33`.
- Corrected test commit (uses exported manifest API, not an internal unexported helper): `f9fdb0e9362d0dbfea1d795e8e9b287ad55c7c44`.

## Verification
- Test source reviewed after correction.
- PowerShell 5.1/7 and CI have not been run. Do not treat the added cases as passed.
- No network request, image download, runtime launch or host setting change occurred.

## Resume
1. Run the new test and existing RuntimeManifest.Tests.ps1 on Windows PowerShell 5.1 and PowerShell 7.
2. Run exact-SHA Windows CI and inspect logs.
3. Fix failures before expanding the manifest.
4. Keep runtime selection deferred until guest provenance, independent hashes, license/redistribution approvals and target-host evidence exist.

No PR merged; no default branch modified.
