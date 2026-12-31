# Android Desktop Lite — Run 25 handoff

Branch: work/run25-strict-manifest-uris-20261231
Module commit: 196c63f5756f0ea411036e4a1b40053c622527ff
Test commit: 1dc4b2032b023e3f3dd7e524428f7ebc921f9996

## Changes
- HTTPS manifest URLs now reject whitespace and Unicode control characters before parsing.
- URI validation requires a well-formed absolute URI, HTTPS scheme, non-empty host, no user-info and no fragment.
- Regression cases cover sourceUrl user-info, downloadUrl fragment and malformed licenseUrl escape.

## Verification
PowerShell 5.1/7 and GitHub Actions were not run. No guest was downloaded or started, no host settings were changed, and no runtime candidate was approved.

## Resume
Run tests/RuntimeManifest.Tests.ps1 under Windows PowerShell 5.1 and PowerShell 7, then inspect exact-head CI. Keep runtime selection fail-closed pending guest provenance and redistribution approval.
