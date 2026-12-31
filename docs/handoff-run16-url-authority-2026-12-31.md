# Run 16 handoff — 2026-12-31

## Source changes
- `src/RuntimeManifest/RuntimeManifest.psm1`: HTTPS URL validation now rejects embedded user information and fragments.
- `tests/RuntimeManifest.Tests.ps1`: added regression cases for source URL userinfo, download URL fragments and license URL userinfo.

## Verification
- Commits: `da89bd7e60fc0668739fe6ad4dcc3b0a30dbd3b1` (module), `95453df3cdecc36c6c5b26b3e1c295e9ebefdc4e` (tests).
- GitHub Actions push-run query for the test commit returned no runs; combined status returned no statuses.
- PowerShell 5.1/7 were not executed in this cycle. The regression tests are added but not yet verified.

## Resume
1. Run `tests/RuntimeManifest.Tests.ps1` in Windows PowerShell 5.1 and PowerShell 7.
2. Fix any compatibility or assertion failures before further changes.
3. Query exact-head CI for the resulting tested SHA.
4. Keep guest approval blocked until provenance, hash and redistribution review are complete.

No guest image was downloaded or installed; Windows security settings were not changed.