# Patch 047 — retry transient atomic report publication races

Branch: `work/patch-046-unicode-report-output-path-20270101`
Base: Patch 046 Unicode report path regression.

## Finding
The Patch 046 push run passed, but the pull-request merge-context run failed in the existing concurrent report-writer regression. The test counted PowerShell jobs in the `Completed` state as successful even when their script emitted errors. The final report remained the sentinel `initial-report`, exposing a real test gap and an intermittent publish race.

## Changes
- `tools/Get-HostCapabilities.ps1`: retry transient `IOException` failures from atomic replace/move up to four bounded attempts, with a short 15 ms pause. Persistent failures still surface; locked destinations are not overwritten.
- `tests/HostProbe.Output.Tests.ps1`: concurrent jobs now emit an explicit success marker only after the report command returns, and the test counts those markers rather than job state. Applies to both missing-parent and existing-destination concurrency cases.
- Patch 046 Unicode path regression remains in the same branch.

## Verification
- Atomic publication retry commit: `8257c641b84dc7ffb4c98f1e0ce9753a4ba604d6`.
- Concurrency assertion commit: `34bfa05127d27c33aad855d78e3e23c59ecfe5bc`.
- Previous Patch 046 push run `53150905534` passed before the retry/test changes.
- Previous PR merge-context run `53150927234` failed: PowerShell 5.1 and 7 both exposed the concurrency-test defect. New exact-head CI is pending; no pass claimed.
- Synthetic host filesystem only; no Android guest/provider selected, installed or launched. Patch 018 remains NOT RUN.

## Resume
Run the Windows PowerShell 5.1 and PowerShell 7 matrix on the updated head. Inspect both job result markers and final JSON validity. If a lock-related regression appears, retain the existing locked-destination preservation test.
