# Patch 046 — Unicode host report output paths

Branch: `work/patch-046-unicode-report-output-path-20270101`
Base Patch 045: `bb1ea5293267007fcfb5de037df1e567eee05790`

## Change
Added a Windows PowerShell output regression that writes the host capability report beneath a newly created directory and filename containing non-ASCII characters. The test verifies the output exists, parses as a complete versioned JSON report, and leaves no temporary or backup siblings.

## Verification
- Test commit: `917bf74e467845c78a72b9cfd78830d278d89daa`.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending.
- Synthetic host filesystem only. No Android guest/provider selected, installed or launched; Patch 018 remains NOT RUN.

## Resume
Run the complete Windows PowerShell 5.1 / PowerShell 7 matrix and confirm Unicode path creation and JSON parsing in both interpreters.
