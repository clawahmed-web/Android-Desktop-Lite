# Changelog

## Patch 050 — report write failure preservation
- Added a deterministic partial-write IOException regression.
- Verifies the primary write error remains visible, the existing report destination remains unchanged, and temporary/backup artifacts are cleaned.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending; synthetic filesystem only.

## Patch 049 — publication cleanup error precedence
- Added a cleanup-aware publication wrapper that attempts both temporary and backup artifact deletion.
- Preserves the original publication error when cleanup also fails; reports cleanup-only errors after attempting both deletions.
- Deterministic callback regressions and exact-head Windows PowerShell 5.1 / PowerShell 7 CI passed in run 53167475898.

