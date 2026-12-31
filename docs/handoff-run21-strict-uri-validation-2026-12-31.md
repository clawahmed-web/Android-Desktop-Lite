# Run 21 — Strict URI validation

- Tightened HTTPS validation with `Uri.IsWellFormedUriString` before parsing.
- Rejects userinfo and fragments after parsing.
- Added regressions for credential-bearing source URLs, download fragments and malformed percent escapes.
- PowerShell 5.1/7 execution and exact-head CI have not yet run.
- No guest was downloaded, installed or launched; no host settings changed.
- Resume by running RuntimeManifest.Tests.ps1 under Windows PowerShell 5.1 and PowerShell 7 on the final commit.
