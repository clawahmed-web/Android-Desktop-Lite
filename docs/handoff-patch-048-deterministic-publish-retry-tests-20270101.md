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

## SHA and CI reconciliation
- Initial Patch 048 implementation/test commit: `5cd3fc50ff2b36ec1a8f448ff1d8c2b7dde85355`.
- Windows Actions run [53164256356](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53164256356) completed successfully in PR merge context commit `c2cd54183a2fa6486791c346366fa53ea47bbee0`; logs show all six suites passed under Windows PowerShell 5.1 and all six passed under PowerShell 7, including `AtomicReportPublisher.Tests.ps1`.
- Follow-up test commit `a15d104621fb9438a886ae746e0896a18d4e1a53` adds a one-attempt-budget case after that run. This additional assertion has NOT been run by CI yet; do not claim it passed.
