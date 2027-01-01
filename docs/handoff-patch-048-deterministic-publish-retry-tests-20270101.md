# Patch 048 — deterministic atomic publication retry tests

Branch: `work/patch-048-deterministic-publish-retry-tests-20270101`
Base: Patch 047 final HEAD `545feb3d05619c603637a2700096205014a385ed`

## Change
- Extracted the bounded IOException retry loop into `src/HostProbe/AtomicReportPublisher.psm1`.
- Production publishing still uses the same atomic File.Replace/File.Move operation, four attempts and 15 ms pause.
- Added a callback seam for deterministic tests; no production runtime provider or guest behavior is changed.
- Added tests for persistent IOException exhaustion, transient recovery on attempt three, prior destination preservation and non-I/O exception propagation.
- Included the new test in the local matrix runner and GitHub Actions path filters.

## Verification
- Exact source/test SHA: pending.
- Run Windows PowerShell 5.1 and PowerShell 7 through `tests/Invoke-RuntimeAdapterMatrix.ps1`.
- Synthetic file publication only. No Android guest/runtime was selected, installed or launched; Patch 018 remains NOT RUN.

## Resume
Inspect exact-head CI logs for both PowerShell versions. If the matrix passes, continue Patch 049 by testing cleanup-error precedence without masking the original publication failure.
