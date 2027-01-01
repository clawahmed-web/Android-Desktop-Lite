# Patch 040 — Failed atomic host report replacement

Branch: `work/patch-040-atomic-report-failure-cleanup-20270101`
Base Patch 039: `78e417cb73ab69f8eebeb0146d224d958667adee`

## Change
Extended `tests/HostProbe.Output.Tests.ps1`:
- Creates a prior report containing a sentinel value.
- Opens the destination with `FileShare.None` to force replacement to fail.
- Requires the report writer to surface failure rather than claim success.
- Confirms the previous report content is unchanged.
- Confirms temporary and backup sibling files are cleaned after failure.

No production Android runtime/provider selection, installation, or launch is performed. Patch 018 remains NOT RUN.

## Verification
- Test change commit: `3db0a95a0a033a4547f314b6e7511defc015bb70`.
- Exact Windows PowerShell 5.1 and PowerShell 7 CI is pending. The managed Linux execution environment has no PowerShell interpreter, so no local PowerShell run is claimed.
- This regression is synthetic file-system behavior only; it does not satisfy Android guest acceptance.

## Resume
Inspect the exact-head GitHub Actions matrix and both interpreter jobs. If the lock behavior differs across PowerShell/.NET versions, adjust the test setup without weakening the preservation/cleanup assertions. Keep Patch 018 NOT RUN until an approved guest and intended Windows host are supplied and the user separately approves any terms or installation.

## Exact-head CI result
- GitHub Actions run [53139572493](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53139572493) passed on final docs-updated branch HEAD `5a7b29b8fc0cd76915af51eb2bddfe24be3171bc`.
- The Windows PowerShell 5.1 / PowerShell 7 matrix job completed successfully.
- This is synthetic host-file regression coverage only. No Android guest was selected, installed or launched; Patch 018 remains NOT RUN.
