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

Verification: first Windows matrix run `53137426462` failed in HostProbe.Output.Tests.ps1 because File.Replace rejected a null backup path under both PowerShell 5.1 and 7. The Runtime Adapter suites and HostProbe.Tests.ps1 passed. The implementation was corrected to supply a unique backup path and clean it in finally; the output test now checks `.tmp` and `.bak` cleanup. A corrected exact-head matrix is pending. No local PowerShell execution is claimed. No Android Guest was selected, installed or launched; no host boot/security settings were changed. Patch 018 remains NOT RUN.

Resume: inspect exact-head matrix jobs. If `File.Replace` behaves differently on the runner, fix only the atomic output path and rerun both interpreters. Keep Patch 021 provider selection blocked pending license/provenance and intended-host evidence.

Correction commits: source df630b4642720ac45c8470df79fb8950285187ca; output test b4b0bcc6d86c8d6918a9539e322bc6b779d92a27. Progress update: 62243ab419184c59b3882c386f2fc9af3b20ec8c. Next-patch update: e1cd82e73663e853267863373d60e16456449779.


Corrected CI evidence: run `53137531217` passed on code/test head `b4b0bcc6d86c8d6918a9539e322bc6b779d92a27` with PR merge ref `44f20a125f57bb6cfdb2da9edcb009256bd27d42`. Windows PowerShell 5.1 and PowerShell 7 each passed all five test scripts; ten matrix entries exited 0. The earlier run `53137426462` failed on null File.Replace backup path and was corrected. A follow-up run on documentation-only final HEAD `e077fd0b5b00a05fb126347024e084a0fa105e25` was still running at the time of this update. Progress commit: e404e075f32d19391493dc05dd66d837dc96bdaa.


Final branch reconciliation: docs-only final HEAD `1aecef7b91a8c54c03ab700440e6f86ebc9333e0`; no runtime or test source changed after the successful workflow. Run `53137558041` passed on code-plus-status HEAD `e077fd0b5b00a05fb126347024e084a0fa105e25` and PR merge ref `53c2afa4b83cf6f743ebf51aacd10bdf24735b68`. The exact implementation/test SHA is `b4b0bcc6d86c8d6918a9539e322bc6b779d92a27`. Final progress commit: 534354932833aae7c2655ab8e7b266a7e241b03f.
