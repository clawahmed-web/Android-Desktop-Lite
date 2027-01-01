# Patch 039 — Atomic host capability report output

Branch: work/patch-039-atomic-host-report-write-20270101
Base: Patch 038 `da9cdcc66f2d969254d919bbeca5e5be7ac7d4f8`.

Changes:
- `tools/Get-HostCapabilities.ps1`: output is written to a unique temporary file in the destination directory, then moved into place or atomically replaces the existing destination with `System.IO.File.Replace`. Cleanup runs in `finally`; the previous report is not deleted before replacement.
- `tests/HostProbe.Output.Tests.ps1`: verifies new-file creation, replacement of an existing report, valid JSON schema marker and no leftover `.tmp` files.
- `tests/Invoke-RuntimeAdapterMatrix.ps1`: runs existing Runtime Adapter suites plus HostProbe.Tests.ps1 and HostProbe.Output.Tests.ps1 under both Windows PowerShell 5.1 and PowerShell 7.
- `.github/workflows/runtime-adapter-matrix.yml`: path filters include HostProbe source, test and script changes.

Commits:
- Atomic write: 3b392a54d866cd3512ec1194c1b5ef8e6ff2f9c3
- Test: c7424626ead71f33e9c2c60fc3b99ef0d5452f
- Matrix runner: fec45d7b971e05f9f4a4a2cbf95f781b9d10016c
- Workflow: c8c1e402ddffad6fa4088018f9308873568ad130
- Progress: e7e41a77c8a76fcccd4dfaf73c3e5fbc8f24b028
- Next patch: 5caa6e9a013da515185039aa51ac1df10eb3f20c

Verification: Windows CI pending. No PowerShell execution in this Linux environment. The test is designed to run in both supported Windows interpreters. No Android Guest was selected, installed or launched; no host boot/security settings were changed. Patch 018 remains NOT RUN.

Resume: inspect exact-head matrix jobs. If `File.Replace` behaves differently on the runner, fix only the atomic output path and rerun both interpreters. Keep Patch 021 provider selection blocked pending license/provenance and intended-host evidence.
