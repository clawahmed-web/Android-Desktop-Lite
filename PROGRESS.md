# Progress

## Current branch checkpoint — Patch 028
- Repository: clawahmed-web/Android-Desktop-Lite
- Branch: `work/patch-028-matrix-input-guard-20270101`
- Base Patch 027: `c73e7bc848550a9686646df7151b8db770be077f`
- Runner guard implementation: `4c9c411d4a507618e1300d454e17726716e41815`
- Regression contract update: `e7e248587c8433ff65054db1499ff79471f2c142`
- Patch 028 requires exactly two distinct, non-empty PowerShell executable names and initializes the native child exit-code variable before each invocation.
- RuntimeAdapter.Tests.ps1 now checks that the matrix runner retains these fail-closed guards.
- The first Windows runs exposed two existing defects: a truncated candidate validation block plus orphaned module text causing parser errors, and stale `$LASTEXITCODE` handling for child scripts. Both were repaired; the runner now captures `Start-Process` exit codes.
- Exact source/test SHA `f5ef868603478e0f916e9b65906d6aa01bbe1bf9` passed run 53057686873 on Windows PowerShell 5.1 and PowerShell 7 (both exit code 0).
- Added `.github/workflows/runtime-adapter-matrix.yml` on `windows-latest`, triggered for relevant PR/push changes and manual dispatch; it invokes the matrix runner so both interpreters are exercised.

## Verification
- Exact-head GitHub Actions lookup for `e7e248587c8433ff65054db1499ff79471f2c142`: no run returned at handoff time.
- Windows PowerShell 5.1 and PowerShell 7 are not available in this Linux execution environment; no PowerShell execution is claimed.
- No Android guest/runtime has been selected, installed or launched. No host settings were changed.

## Resume
1. Run `tests/Invoke-RuntimeAdapterMatrix.ps1` on Windows with both PowerShell 5.1 and PowerShell 7.
2. Inspect each child exit code and fix any failure.
3. Continue the runtime provenance/licensing/host evidence gate. Keep Patch 018 guest acceptance NOT RUN until a guest and host are explicitly approved.

Do not merge PRs without explicit user approval.

## Current branch checkpoint — Patch 029
- Branch: `work/patch-029-runtime-candidate-cap-20270101`
- Exact source/test SHA: `259738d9b5d32a3565d1fbd43f59bba8858e13c3`
- Runtime adapter enumeration rejects more than 256 candidates before allocating normalized candidate objects.
- Added a simulated 257-candidate regression.
- Exact-head GitHub Actions [run 53060412587](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53060412587) passed on Windows PowerShell 5.1 and PowerShell 7.
- Simulated adapter contract only; no production Android guest/runtime selected, installed, or launched. Patch 018 remains NOT RUN.

Resume from this branch. Keep runtime provenance, licensing, host readiness, and user approval gates closed until evidence exists. PR [#13](https://github.com/clawahmed-web/Android-Desktop-Lite/pull/13) is stacked on Patch 028 and remains unmerged.

## Patch 030 — stream-limit runtime enumeration
- Changed adapter candidate collection to consume at most 257 pipeline outputs (`Select-Object -First 257`) before applying the existing 256-item rejection. This prevents eagerly materializing an arbitrarily large PowerShell output stream before the cap check.
- Existing 257-candidate regression remains the boundary check; exact-head CI is pending. No real Android runtime was launched.
- Resume: inspect Windows PowerShell 5.1 and PowerShell 7 exact-head CI, then continue Patch 021 provider selection only after the approved guest/backend gate is resolved.


## Patch 031 — candidate limit boundary regression (2027-01-01)
- Added a dedicated PowerShell test for accepting exactly 256 candidates and rejecting 257 with `INVALID_ADAPTER_RESPONSE`.
- Extended the Windows PowerShell 5.1 / PowerShell 7 workflow to execute the boundary regression after the existing adapter matrix.
- Exact-head CI is pending. Tests use a simulated adapter; no production Android guest/runtime is claimed.
- Resume: inspect both interpreter results and the boundary step logs. Keep guest/provider approval and Patch 018 acceptance gates closed.
- Exact-head PR workflow [run 53074072512](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53074072512) completed successfully: Windows PowerShell 5.1/PowerShell 7 matrix and 256/257 boundary regression both passed. Simulation-only; no production guest launched.


## Patch 032 — runtime guest observation identity contract (2027-01-01)
- Added a PowerShell regression that exercises Runtime mode with synthetic callbacks and requires start to be confirmed by a matching guest instance readiness observation and stop by a matching instance exit observation.
- Added a negative case proving that an observation for a different instance is rejected.
- Extended the two-version matrix runner to execute the existing adapter suite, 256/257 boundary test, and observation contract test under both Windows PowerShell 5.1 and PowerShell 7.
- This is a synthetic adapter contract test only. It does not launch a real guest or satisfy Patch 018.
- Exact-head CI pending.
- Resume: inspect the Windows PowerShell 5.1/7 jobs and the observation test logs; keep production provider selection blocked until licensing, provenance and intended-host evidence are complete.


## Patch 033 — guest observation candidate identity (2027-01-01)
- Extended the Runtime-mode observation regression with a wrong-candidate observation and an invalid state token; both must fail closed with `INVALID_ADAPTER_RESPONSE`.
- Exact branch HEAD before documentation: `3ec7b0f6d6cad3c89cf56f94a61ae9bc6b6269ed`.
- Exact-head GitHub Actions run [53087080659](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53087080659) succeeded. The Windows PowerShell 5.1 / PowerShell 7 matrix step passed.
- Synthetic contract tests only. No Android guest/runtime was selected, installed or launched; Patch 018 remains NOT RUN.


## Patch 035 — repair stop identity regression (2027-01-01)
- Fixed the synthetic wrong-candidate stop observation so the start operation first returns a matching `ready` observation, allowing the test to reach Stop; only the stop operation returns the deliberately mismatched candidate identity.
- This corrects the test fixture, not production runtime behavior.
- Source/test commit: `2fc2e0498d5d6f59e046c94eb21ec58b3a92fd89`.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI must run before acceptance. The previous Patch 034 matrix failed on this fixture in both interpreters; other matrix tests passed.
- No real Android guest was launched. Patch 018 remains NOT RUN.


- Patch 035 exact-head CI result: matrix run [53099354277](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53099354277) passed on `ae560a09bd129c34d7ce1369fc9e3137c7766375`; evidence gate run [53099354280](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53099354280) passed in PowerShell 5.1 and PowerShell 7. The stop-identity regression now reaches the Stop phase and rejects the mismatched candidate. No real Android guest was launched; Patch 018 remains NOT RUN.


## Patch 035 exact-head CI reconciliation — 2027-01-01
- Runtime Adapter PowerShell matrix passed on `3b2e6c92a3da2905ea747a8044deadc1671e51c7`: run `53105507416`.
- Runtime Evidence Gate passed on the same exact SHA: run `53105507414`.
- Added `docs/handoff-patch-035-exact-head-ci-20270101.md`; handoff commit `6394cb80426fc75c09660b396108a1cfa08835d3`.
- Synthetic contract tests only. Patch 018 remains NOT RUN; no production guest selected, installed or launched.


## Patch 036 — stop guest-instance identity regression (2027-01-01)
- Added a synthetic negative test requiring Stop to reject an exited observation with a different guest instance ID after a successful matching Start.
- Implementation/test commit: `18e146fb4446c05bb481b6e2dc50201d5ab1a02e`.
- Handoff: `docs/handoff-patch-036-stop-instance-identity.md` (commit `7530d669decbd86798b71a55d30ea073cc2334d4`).
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending. No production guest selected or launched; Patch 018 remains NOT RUN.


## Patch 037 — malformed observation identity regressions
- Added negative tests rejecting array-valued candidate identity and empty guest instance GUID in Runtime observations.
- The source guard already rejects these malformed values; this patch adds explicit regression coverage.
- Exact-head PowerShell matrix pending. Synthetic tests only; no real guest launch. Patch 018 remains NOT RUN.
- Handoff: `docs/handoff-patch-037-observation-shape-guard.md`.


## Patch 038 — observation state scalar guard (2027-01-01)
- Added a negative regression proving that an array-valued `state` observation is rejected even when it contains the token `ready`.
- Implementation/test commit: `426be8f7013b1b4a712956e0cf12164cd2b1dabe`.
- Handoff: `docs/handoff-patch-038-observation-state-type.md`.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI is required; no local PowerShell execution or real Android guest launch is claimed.
- Patch 018 remains NOT RUN; runtime/provider approval and intended-host evidence remain outstanding.


## Patch 039 — atomic host capability report output (2027-01-01)
- `tools/Get-HostCapabilities.ps1 -OutputPath` now writes a UTF-8 temporary file beside the destination, then moves it into place or uses File.Replace for an existing report. A finally block removes any remaining temporary file; a failed replacement leaves the previous report intact.
- Added `tests/HostProbe.Output.Tests.ps1` covering create, replace, JSON parseability and temporary-file cleanup.
- Extended `tests/Invoke-RuntimeAdapterMatrix.ps1` to run HostProbe.Tests.ps1 and HostProbe.Output.Tests.ps1 under Windows PowerShell 5.1 and PowerShell 7; updated workflow path filters.
- Exact-head Windows CI pending. No real guest was selected or launched; Patch 018 remains NOT RUN.


## Patch 039 CI failure and correction — 2027-01-01
- First Windows PowerShell 5.1/7 run `53137426462` failed only in HostProbe.Output.Tests.ps1: .NET File.Replace rejected a null backup path. Runtime Adapter and HostProbe.Tests.ps1 passed in both interpreters.
- Corrected `Get-HostCapabilities.ps1` to pass a unique sibling backup path to File.Replace and remove both temporary and backup files in finally. Extended output regression to assert both are cleaned.
- Correction commits: source `df630b4642720ac45c8470df79fb8950285187ca`; test `b4b0bcc6d86c8d6918a9539e322bc6b779d92a27`.
- Re-run exact-head matrix required. No production guest or backend selected; Patch 018 remains NOT RUN.


## Patch 039 corrected CI result — 2027-01-01
- Corrected PowerShell matrix run `53137531217` completed successfully on code/test head `b4b0bcc6d86c8d6918a9539e322bc6b779d92a27` (PR merge ref `44f20a125f57bb6cfdb2da9edcb009256bd27d42`). Both Windows PowerShell 5.1 and PowerShell 7 passed all five suites: RuntimeAdapter, Boundary, Observation, HostProbe and HostProbe.Output. All ten interpreter/test entries exited 0.
- The first failure `53137426462` was fixed by providing a non-empty unique backup path to File.Replace and cleaning it. A further run on documentation-only final branch HEAD `e077fd0b5b00a05fb126347024e084a0fa105e25` was still in progress at the time of this update.
- No production Android guest was selected or launched; Patch 018 remains NOT RUN.


## Final branch reconciliation — Patch 039
- Documentation-only HEAD after CI reconciliation: `1aecef7b91a8c54c03ab700440e6f86ebc9333e0`.
- Runtime/test implementation is unchanged from code/test SHA `b4b0bcc6d86c8d6918a9539e322bc6b779d92a27`; final-head workflow `53137558041` passed on the preceding code-plus-status HEAD `e077fd0b5b00a05fb126347024e084a0fa105e25` and PR merge ref `53c2afa4b83cf6f743ebf51aacd10bdf24735b68`.
- No additional runtime test was needed for the documentation-only commit. Patch 018 remains NOT RUN.


## Patch 040 — failed atomic report replacement regression (2027-01-01)
- Extended `tests/HostProbe.Output.Tests.ps1` to hold an existing destination with `FileShare.None`, invoke the report writer, and require replacement to fail without altering the prior report contents.
- The regression also requires temporary and backup sibling files to be cleaned after the failed replacement.
- Test commit: `3db0a95a0a033a4547f314b6e7511defc015bb70`.
- Exact Windows PowerShell 5.1 / PowerShell 7 matrix verification is pending; no PowerShell interpreter is available in this Linux harness.
- This is a synthetic file-system regression only. No production Android guest/provider was selected, installed or launched; Patch 018 remains NOT RUN.

- Exact branch-head Windows CI run [53139572493](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53139572493) passed on final docs-updated HEAD `5a7b29b8fc0cd76915af51eb2bddfe24be3171bc`; the PowerShell 5.1 / PowerShell 7 matrix job completed successfully.
- This verifies the synthetic PowerShell regression matrix only. Patch 018 remains NOT RUN.


## Patch 041 — directory output target failure regression (2027-01-01)
- Extended `tests/HostProbe.Output.Tests.ps1` to pass an existing directory as the report output path.
- The test requires the writer to fail, preserve the directory, and remove any sibling temporary/backup files.
- Test commit: `071b7e98ef6f3a2d5bf2d28eb2fd8de8d7730b02`.
- Exact Windows PowerShell 5.1 and PowerShell 7 matrix is pending. No local PowerShell run is claimed.
- This is synthetic host filesystem coverage only. No Android guest/provider was selected, installed or launched; Patch 018 remains NOT RUN.


## Patch 041 final verification — 2027-01-01
- Windows PowerShell 5.1 / PowerShell 7 matrix passed on final docs-updated HEAD `d27ada2a01e8729fe18f3f6dffe8ec16657e825d` in run `53140133754`.
- The same matrix passed on code/test SHA `071b7e98ef6f3a2d5bf2d28eb2fd8de8d7730b02` in runs `53140116068` and `53140105337`.
- PR #26 description updated with exact evidence. PR remains open, draft, and unmerged.

## Patch 042 — parent path is an existing file
- Added a regression that passes a report path whose parent component is an existing regular file.
- Requires the writer to fail, preserve the parent file contents, and leave no temporary or backup files.
- Test commit: `862972dc7d3e0898b75762afe5cfd35b533bb4df`.
- Exact Windows PowerShell 5.1 / PowerShell 7 matrix passed on code/test SHA `862972dc7d3e0898b75762afe5cfd35b533bb4df` in run `53140531795`. Final docs-updated HEAD: `3a52d1247d54bffa85986b0b4556538c18dc10f4` (handoff-only commit).
- Synthetic host filesystem coverage only. No Android guest/provider selected, installed or launched; Patch 018 remains NOT RUN.


## Patch 043 — create missing nested report directories
- Added a regression for writing a report beneath a two-level parent directory that does not yet exist.
- Requires parent-directory creation, valid versioned JSON output, and cleanup of temporary/backup files.
- Test commit: `15d366c1406c9c7494f00d4ae54f7061ccea3521`.
- Windows PowerShell 5.1 / PowerShell 7 matrix passed on code/test SHA `15d366c1406c9c7494f00d4ae54f7061ccea3521` in run `53145560999`. Exact docs-updated HEAD `231ef9a73a6d5eeca37cfab7c75f1e4ac3cde087` PR run `53145583018` remains in progress at last check.
- Synthetic host filesystem only; no Android guest/provider selected, installed or launched. Patch 018 remains NOT RUN.
- Handoff: `docs/handoff-patch-043-create-missing-output-directory-20270101.md`.


## Patch 044 — concurrent atomic host report writes (2027-01-01)
- Added a regression that launches two independent PowerShell jobs writing to the same existing host capability report.
- Requires bounded completion, at least one successful writer, a complete final versioned JSON report, and no temporary/backup files.
- Test commit: `00012ff8269df06c57ec8722c3b0c67a710720f1`; handoff: `docs/handoff-patch-044-concurrent-host-report-write-20270101.md`.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending. Synthetic host filesystem only; no guest selected or launched. Patch 018 remains NOT RUN.
- Verification result: PR run [53146266138](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53146266138) passed on merge commit `395c06a78013d9a3d66ca1bda388023d0daaf238`, including PR head `85c2fdd3d58fd2b3179807843df238ed4cfd2a5e). Windows PowerShell 5.1 and PowerShell 7 both passed the full suite; the new concurrent write regression printed PASS under both interpreters.


## Patch 045 — concurrent creation of nested report directories (2027-01-01)
- Extended the Windows PowerShell output regression with two independent writers targeting the same report beneath a previously missing two-level parent directory.
- Requires bounded completion, at least one successful writer, a complete versioned JSON report, and cleanup of temporary/backup siblings.
- Test commit: `e70edbfdc0853d020a5010d3794eb27abb96ad53`.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending. Synthetic host filesystem only; no Android guest/provider selected, installed or launched. Patch 018 remains NOT RUN.

- Exact PR run [53148918211](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53148918211) passed on the merge commit containing Patch 045. Windows PowerShell 5.1 and PowerShell 7 both passed all five suites; the concurrent nested-directory regression passed under both interpreters.


## Patch 046–047 — Unicode paths and concurrent atomic report publication (2027-01-01)
- Branch: `work/patch-046-unicode-report-output-path-20270101`; PR #33 is open, draft, unmerged, stacked on Patch 045 PR #31.
- Patch 046 added Unicode directory/file output coverage.
- Patch 047 added bounded retry for transient `IOException` races in atomic replace/move and fixed the concurrency tests to require explicit writer success markers rather than treating PowerShell job state `Completed` as success.
- Final PR merge-context CI run [53151179435](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53151179435) passed on final branch HEAD `d1520da368861c545d71720ae3267e3d51289c12`: Windows PowerShell 5.1 and PowerShell 7 both passed all adapter, boundary, observation, host-probe and output suites.
- Unicode output, concurrent nested-directory creation, concurrent replacement, locked-destination preservation, and cleanup regressions passed.
- Synthetic host filesystem only. No Android guest/provider selected, installed or launched; Patch 018 remains NOT RUN.

## Resume — Patch 048
- Start from the current Patch 047 branch HEAD and inspect PR #31/#33 plus exact-head CI.
- Next repository-only candidate: verify output report cleanup and destination integrity when a retry exhausts its budget under a persistent sharing violation, with a deterministic injected filesystem seam rather than timing-only assumptions.
- Keep runtime provider selection blocked and Patch 018 NOT RUN until the user selects/approves a guest and intended Windows host.
- Do not merge PRs without explicit user approval.


## Patch 048 — deterministic publication retry exhaustion (2027-01-01)
- Extracted the bounded atomic-publication retry loop into `src/HostProbe/AtomicReportPublisher.psm1`, keeping the production behavior at four IOException attempts and a 15 ms delay.
- Added deterministic callback-driven tests for persistent failure (exactly four attempts), transient failure followed by success, preservation of the previous destination and non-I/O error propagation.
- Added the new suite to the Windows PowerShell 5.1 / PowerShell 7 matrix and its path filters.
- Exact-head matrix result is pending; no Android guest/runtime was selected, installed or launched. Patch 018 remains NOT RUN.


## Patch 048 verification reconciliation
- Initial implementation/test SHA: `5cd3fc50ff2b36ec1a8f448ff1d8c2b7dde85355`; Actions run [53164256356](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53164256356) passed in PR merge context `c2cd54183a2fa6486791c346366fa53ea47bbee0`. Logs show 6/6 suites passed under Windows PowerShell 5.1 and 6/6 under PowerShell 7, including the new retry suite.
- Additional single-attempt-budget regression commit: `a15d104621fb9438a886ae746e0896a18d4e1a53`; added after the green run and NOT YET VERIFIED. Re-run the matrix on this updated source/test SHA before acceptance.


## Patch 049 — publication cleanup error precedence (candidate; exact-head CI verified)
- Added a cleanup-aware publication wrapper that attempts both temporary and backup artifact deletion.
- Preserves the original publication exception when cleanup also fails; reports cleanup-only failures after both deletions are attempted.
- Added deterministic tests for primary-error precedence, cleanup continuation, and cleanup-only failure reporting.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI passed in run 53167475898.
- Synthetic local files only. Patch 018 remains NOT RUN.


## Patch 050 — report write failure preservation (candidate; exact-head CI pending)
- Added a deterministic regression in `tests/AtomicReportPublisher.Tests.ps1` that writes a partial temporary report then injects an IOException.
- Confirms the original write exception is preserved, the existing destination content is unchanged, and temporary/backup artifacts are cleaned.
- Branch: `work/patch-050-write-failure-preservation-v2-20270101`, stacked on Patch 049 PR #35.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending.
- Synthetic local files only. No Android guest/runtime selected, installed or launched; Patch 018 remains NOT RUN.


## Patch 051 — backup cleanup after successful publication (2027-01-01)
- Added a deterministic cleanup-failure regression after a successful publication callback.
- Verifies the cleanup error is surfaced, temporary cleanup still occurs, and the newly published destination is not reverted or corrupted.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending. Synthetic host filesystem only; Patch 018 remains NOT RUN.
- Branch: `work/patch-051-backup-cleanup-after-publish-20270101`.


## Patch 051 CI correction (2027-01-01)
- Initial matrix run `53170416601` exposed test placement after the harness temporary-directory cleanup; both PowerShell versions failed at the first setup write for the new scenario.
- Moved the scenario before the success marker and inside the `try` block so the temporary root remains available. Exact-head rerun pending.


## Patch 053 — reject corrupted lifecycle model entries
- `Test-AndroidDesktopLiteLifecycleModel` now validates every stored instance key and state against the model's identifier grammar and explicit state allowlist.
- Added regressions for unknown internal states and malformed stored IDs; both must return `INVALID_MODEL`.
- Added `RuntimeLifecycle.Tests.ps1` to the Windows PowerShell 5.1 / PowerShell 7 matrix and added workflow path filters for `src/RuntimeLifecycle/**` and the lifecycle test file.
- Implementation commit: `a3aaa72790acba4df508431193bb3967865f989f`
- Test commit: `a953d801f2e0264ce05ddbd805f0c704d9ef5c19`
- Matrix inclusion commit: `9b2d8dfbf47996225d740c27214e6eb6ac5a4ed2`
- Workflow trigger commit / branch checkpoint: `76fd16aa4048885be82c926eeaf1559d6a73c0c7`
- Exact-head push and pull_request run lookups returned no workflow run yet. PowerShell is unavailable locally, so no local PowerShell pass is claimed.
- This remains a simulation-only model validation; it does not launch an Android guest or satisfy Patch 018.


## Patch 053 exact-head failure and repair — 2027-01-02
- The Windows matrix exposed a real PowerShell parser failure in `src/RuntimeLifecycle/RuntimeLifecycle.psm1`: the lifecycle model validator had been truncated inside its identifier regex, leaving an unterminated expression and function.
- Restored the complete fail-closed validator: every stored key must match the instance-ID grammar, every value must be a string in the explicit lifecycle state allowlist, and the function returns false for any corrupt entry.
- Repair commit: `a6affaf67e5700883f0c6559c003d9f08c350e62`.
- Updated the workflow push path filter to include `src/RuntimeLifecycle/**` and `tests/RuntimeLifecycle.Tests.ps1`, commit `c273421d37becdf84a2c47360e0655519be60994`.
- Exact-head Windows matrix run `53227742102` for `a6affaf67e5700883f0c6559c003d9f08c350e62` was still in progress at this handoff. Do not mark Patch 053 verified until both Windows PowerShell 5.1 and PowerShell 7 pass.
- Latest branch HEAD at handoff: `c273421d37becdf84a2c47360e0655519be60994`. No Android guest was launched; Patch 018 remains NOT RUN.


## Patch 053 — lifecycle module repair (2027-01-02)
- Failed run `53227819092` exposed a truncated/interleaved PowerShell module; the RuntimeLifecycle test failed under both PowerShell 5.1 and PowerShell 7.
- Replaced the damaged module on isolated branch `work/patch-053-repair-lifecycle-module-20270102`.
- Implementation SHA: `cf0c5f7ce15cd1aa4be593b4ea088bf4289b2ee6`.
- Handoff commit: `08c8fe5ac622cf977ae56c02fc60b9886bf86eef`.
- PR #40 is Draft. Runs `53240195440` and `53240226716` target the implementation SHA and were still in progress at the time of this update.
- This is simulation-only lifecycle validation. Patch 018 remains NOT RUN; no Android guest was installed or launched.


## Patch 054 — case-sensitive lifecycle identifiers and tokens (2027-01-02)
- Tightened lifecycle model validation to require lowercase instance IDs and exact lowercase state tokens; operation and outcome allowlists now use case-sensitive comparisons.
- Added regressions for uppercase creation IDs, corrupted uppercase stored IDs, uppercase states and uppercase operation tokens.
- Source commit: `66dbc096445d4f5fe0a2dc63461f00281322dd1a`.
- Test commit: `fcd5d91798f16e87e80d05445c579c81931ceedc`.
- GitHub Actions PR run [53270829286](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53270829286) passed in merge context `d194e8ba9816d7c0d6e3b1b84a8c0eab9e2b98c4`, which includes Patch 054 head `b3bd0c89fc7201e0228e6ff72a79e72dc0b8f8e1` and base `f529f82d0263006d41f849d1860d80975069757b`. Logs show all seven suites passed under both Windows PowerShell 5.1 and PowerShell 7, including `RuntimeLifecycle.Tests.ps1`.
- No local PowerShell execution is claimed. Simulation-only model validation. No Android guest/runtime selected, installed or launched; Patch 018 remains NOT RUN.


## Patch 055 — EasyDroid candidate evidence (2027-01-02)
- Added EasyDroid crosvm + WHPX as a research-only candidate in `runtime-components.json`; status remains `unreviewed` and redistribution remains `not-evaluated`.
- Updated `docs/decisions/runtime-comparison.md` with upstream AOSP 12 desktop claim, Windows prerequisites, ANGLE/OpenGL ES path, known rendering/orientation/audio limitations, separate WindyAOSP image provenance, and unresolved license/security gates.
- Extended `tests/RuntimeCandidateComparison.Tests.ps1` to require five inventory entries and ensure EasyDroid remains unapproved.
- Added the comparison regression to `tests/Invoke-RuntimeAdapterMatrix.ps1` and expanded workflow path filters.
- Source/evidence commits: `b33e55841496cdca0b87af1d44428492e6e0be0e`, `37eac7e75e3a05b0e958621c6910719db162f493`, `c9f73f02bf0ac6191f2d36a008a643a364269858`, `00a7dfe5fd941b57ceb3ad9f57d49d2b2a0c74f2`.
- Latest code/test head before this progress update: `0f9e3d51c6738ec26fcebbdef320c6630e596b12`. Exact-head PowerShell matrix run `53295661408` was in progress; no pass is claimed yet.
- Handoff: `docs/handoff-patch-055-easydroid-candidate-evidence-20270102.md`.
- PR #42 is open, Draft, based on Patch 054 branch, and unmerged.
- No guest downloaded, installed, selected or launched; no terms accepted and no Windows settings changed. Patch 018 remains NOT RUN.

- Initial exact-head run `53295661408` failed because the regression expected a standalone table row while the candidate evidence is summarized in scorecard columns. The assertion was corrected; the candidate evidence and approval gates were not changed.
- Corrected exact-head run [53295865642](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53295865642) passed on `2fe0322bced949b2f2931346d5c5358e56220246`. Both Windows PowerShell 5.1 and PowerShell 7 completed the eight-suite matrix successfully, including `RuntimeCandidateComparison.Tests.ps1`.


## Patch 056 checkpoint — upstream status reconciliation (2027-01-02)
- Rechecked current EasyDroid upstream README. AOSP 12 desktop is described upstream as stable with 18/18 soak and 134–144 second boot; these are upstream claims, not Android Desktop Lite validation.
- A17/Flounder remains in first-boot bring-up. Installer download/NSIS hooks remain unimplemented.
- EasyDroid remains unreviewed and not-evaluated. No guest image downloaded, installed, selected or launched; Patch 018 remains NOT RUN.
- Handoff evidence addendum: `e9c8bc65890a9709b01a0bd359f643371806df78`.


## Patch 056 — upstream release/component conflict (2027-01-02)
- Rechecked EasyDroid's public releases and current licensing pages. v0.2.0-alpha is listed as released 2026-12-27; the release notes describe crosvm/WHPX and a Windows installer. No installer or guest image was downloaded.
- Identified an unresolved contradiction: THIRD-PARTY-NOTICES describes an included QEMU binary, while docs/licensing.md says QEMU is built separately and crosvm is planned. The release cannot be treated as distribution-cleared until the exact tag/build inventory is reconciled.
- Updated docs/decisions/runtime-comparison.md with the evidence and a fail-closed decision. EasyDroid remains unreviewed and not evaluated; no candidate was selected.
- Patch 018 remains NOT RUN. No host settings changed and no terms accepted.
- Next: inspect exact v0.2.0-alpha tag installer/build manifests and WindyAOSP image manifest/hash/license provenance; then reassess security update cadence.


## Patch 056 — exact release metadata refinement (2027-01-02)
- Added the upstream v0.2.0-alpha installer filename, published size and published SHA-256 to `docs/decisions/runtime-comparison.md`. The installer was not downloaded and its digest was not independently recomputed.
- Reconciled upstream release notes with the current README: the release says its installer contains crosvm; README says the QEMU source directory is historical and not built. The third-party notices still describe a QEMU binary as included, so exact tagged installer contents and redistribution obligations remain unresolved.
- Recorded upstream-only limitations: recents/QuickStep, ARM Houdini startup, x86_32 ABI, package verification and key mapping. No guest or installer was downloaded, installed or launched; no host settings changed; Patch 018 remains NOT RUN.
- Decision update commit: `9863a0683c24c90812d32fd7b4cce2760ece4873`.
- Next: obtain exact tagged build/installer inventory or upstream clarification, then audit WindyAOSP manifest, per-file hashes, licenses and security update cadence. Keep EasyDroid unreviewed/not-evaluated.


## Patch 057 — upstream component inventory clarification (2027-01-02)
- Rechecked the current EasyDroid README and v0.2.0-alpha release notes. The README explicitly describes qemu/ as historical and outside the current crosvm build; the release says the installer embeds crosvm and fetches separate WindyAOSP images through a manifest.
- Narrowed the prior discrepancy: third-party notices describe QEMU obligations for builds that distribute QEMU, but do not prove that the v0.2.0-alpha installer contains a QEMU binary. Exact installer inventory remains unverified because no installer was downloaded or inspected.
- WindyAOSP manifest and per-file hashes, image provenance, full license review and security update cadence remain outstanding. EasyDroid remains unreviewed/not-evaluated and unselected. No guest acquisition or host changes; Patch 018 remains NOT RUN.
- Decision evidence: docs/decisions/runtime-comparison.md. Source checks: https://github.com/Windy-Studio-Dev/EasyDroid and https://github.com/Windy-Studio-Dev/EasyDroid/releases.
