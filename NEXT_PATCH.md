# Next patch

## Patch 006 — Safe diagnostic report format

### Goal
Create a local diagnostic report that is useful for troubleshooting without disclosing identity, secrets, APKs, or full personal paths.

### Tasks
1. Define an allowlist of host/runtime fields that can be exported.
2. Redact user names, credentials, pairing tokens, APK contents, and full paths.
3. Add tests with sensitive fixture values and verify they do not appear in exported output.
4. Keep report generation local and read-only.

### Acceptance criteria
- Export contains only allowlisted diagnostic fields.
- User names, secrets, APK contents, pairing tokens, and full personal paths are absent.
- Tests prove redaction and stable report structure.
- No network access or host configuration changes occur.

### Status
Ready. Patch 005 is verified on main; begin by confirming the latest main head and Patch 006 acceptance criteria.