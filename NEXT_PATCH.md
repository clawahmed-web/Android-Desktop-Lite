## Next checkpoint — Patch 050

Current branch: `work/patch-049-cleanup-error-preservation-20270101`
Current PR: [#33](https://github.com/clawahmed-web/Android-Desktop-Lite/pull/33), stacked on Patch 045 PR #31. Both remain open, draft, and unmerged.

### Completed through Patch 047
- Patch 046: Unicode report output paths.
- Patch 047: bounded retry for transient atomic replace/move races and explicit success-marker assertions for concurrent PowerShell jobs.
- Final merge-context CI [run 53151179435](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53151179435) passed on `d1520da368861c545d71720ae3267e3d51289c12`: Windows PowerShell 5.1 and PowerShell 7 passed all suites.

### Patch 048 — deterministic publication retry exhaustion
- Extracted the bounded IOException retry loop into `src/HostProbe/AtomicReportPublisher.psm1` with a private publish callback seam.
- Added deterministic tests for exactly four persistent failures, early success on the third attempt, preservation of the prior destination on exhausted retries, and immediate propagation of non-I/O failures.
- Added the suite to the Windows PowerShell 5.1 / PowerShell 7 matrix.
- Exact-head CI is pending. No Android guest was selected or launched; Patch 018 remains NOT RUN.

### Patch 049 — publication cleanup error precedence
- Added cleanup-aware publication and deterministic exception-precedence tests.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI passed in run 53167475898.

### Patch 050 candidate
Test partial report write failure and verify the previous destination remains unchanged while partial temporary/backup files are cleaned.

### Hard constraints
- Continue only from the latest branch HEAD; keep PRs stacked and unmerged.
- Synthetic host filesystem tests only.
- No production Android guest/provider selection, install or launch. Patch 018 remains NOT RUN until a specific guest and intended Windows host are explicitly approved.
- Never accept guest terms, download/install guest artifacts, or alter Windows boot settings without explicit authorization.


## Patch 050 — report write failure preservation
- Added an injected partial-write IOException regression.
- Verifies original error propagation, unchanged previously published destination, and cleanup of partial temporary and backup artifacts.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending.
- See [patches/050.md](patches/050.md).

## Next checkpoint — Patch 051
Verify backup cleanup after successful replacement. A cleanup failure must be reported without reverting or corrupting the newly published report.

Current branch: `work/patch-050-write-failure-preservation-v2-20270101`, stacked on Patch 049 PR #35. Keep both PRs open and unmerged pending owner review.


## Patch 051 — backup cleanup after successful publication
- Added regression coverage for backup deletion failure after the new report is already published.
- The test requires error visibility, temporary cleanup, and preservation of the new destination without rollback.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending.

## Next checkpoint — Patch 052
Inspect the publication wrapper for cleanup-path invariants and add a regression proving cleanup of the temporary artifact is still attempted when backup cleanup fails after successful publication. Keep the guest/runtime acceptance boundary unchanged.

Current branch: `work/patch-051-backup-cleanup-after-publish-20270101`, based on Patch 050 PR #37. Keep PRs open and unmerged pending owner review.


## Patch 051 CI correction
- Keep the backup-cleanup regression inside the test harness `try` scope, before the success marker and `finally` cleanup. The initial run failed because the temporary root had already been removed; the test placement is corrected and exact-head CI must rerun.


## Exact-head Patch 051 CI reconciliation — 2027-01-01
- GitHub Actions run [53170650353](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53170650353) passed on exact PR head `ffdfa534c4bae9c60a752118f9973311e8220d13`; the Windows PowerShell 5.1 / PowerShell 7 matrix job completed successfully.
- The current Patch 051 regression already exercises the requested Patch 052 invariant: when backup deletion fails after publication, the cleanup callback is still invoked for the temporary file, the temporary file is absent afterward, the backup failure remains visible, and the newly published destination is preserved.
- Do not duplicate that passing scenario. Next work should inspect cleanup-path invariants for a distinct missing case and add only a new regression if one is identified. Runtime guest selection and Patch 018 acceptance remain gated.
