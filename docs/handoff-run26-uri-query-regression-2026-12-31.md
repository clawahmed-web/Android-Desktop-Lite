# Android Desktop Lite — Run 26 handoff

Branch: work/run26-uri-allowlist-regressions-20261231
Base: work/run25-strict-manifest-uris-20261231
Base SHA: 8268a33b0226177026669c10b166b184569a48cd

## Changes
- Added a positive regression case to tests/RuntimeManifest.Tests.ps1.
- Confirms a well-formed HTTPS source URL with a query string remains valid, preventing URI hardening from rejecting ordinary query parameters.
- RuntimeManifest.psm1 is unchanged in this run; its current absolute HTTPS, host, UserInfo, fragment, whitespace and control-character checks were reviewed.

## Verification
PowerShell 5.1 and 7 were not available/executed in this run. No exact-head CI, guest download, installation, host configuration change or guest boot is claimed.

## Resume
Run tests/RuntimeManifest.Tests.ps1 on Windows PowerShell 5.1 and PowerShell 7 at the final SHA. Preserve fail-closed provenance and redistribution approval gates. Do not infer guest readiness from manifest validation.
