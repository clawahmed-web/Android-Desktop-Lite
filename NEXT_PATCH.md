# Next patch

## Patch 021 — selected runtime adapter

Verified reference preparation commit on main: [87eb301](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/87eb3010e4ef4fbeed5f77ac1636e033e1b77efa).

Verified deadline preparation commit on main: [a1d8b95](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/a1d8b95638a9985f3feb996b8d50603daa0cf7f1).

Verified preparation commit on main: [34911ff](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/34911ff3a48a3d82b6175ee223da775b96661968).

Verified Patch 020 commit on main: [33e2c08](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/33e2c08e8be23aa2ca66360120e2a5c745308f73).

Shared start/stop verification and separate deadlines are prepared and tested with synthetic callbacks. The provider must honor the budget and retain instance ownership for cleanup after a timeout. The [Android Emulator reference check](docs/decisions/android-emulator-reference-check.md) can record the revisions and AOSP image metadata of an existing SDK and selected AVD before live evaluation. Patch 021's concrete provider is BLOCKED pending selection of an approved guest and Windows backend. [Patch 020's decision](docs/decisions/runtime-selection.md) records the required evidence and reasons for deferral. Patch 019's [measurement method](docs/decisions/runtime-performance-baseline.md) is complete on main at [9230f90](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/9230f90f2bf1f75426169eb10cbe902e3d74ddc8). Target-host measurements remain pending.

Resume by identifying a specific guest and confirming its use on the intended Windows host. Run the deferred Patch 018 procedure when the user is ready for the live test. Use the resulting evidence and the performance protocol to revisit the selection, then connect the selected runtime to the [adapter contract](docs/decisions/runtime-adapter-contract.md). Supply the selected provider's readiness and exit observations and verify its behavior with the real guest.

## Patch 018 — deferred live start and stop test

### Goal
Prove that an approved Android test guest can start and stop without altering Windows boot settings or damaging existing host configuration.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Verify that a specific guest/runtime is approved for local testing and that its official terms and source are clear. Do not accept terms or download/install artifacts without explicit user approval.
3. Check host prerequisites and define a reversible test plan, including process ownership, timeout, cleanup, and confirmation that no boot settings are changed.
4. Implement only the minimum isolated launcher needed for the approved test guest; preserve argument-array handling and revalidate paths immediately before launch.
5. Run start, readiness, stop, timeout, and cleanup checks on the approved guest; capture non-sensitive results.
6. If no approved guest or safe host prerequisite is available, record the POC as NOT RUN and do not mark the acceptance complete.

### Acceptance criteria
- The approved test guest starts and stops successfully in the intended desktop context.
- The test does not change Windows boot configuration or leave the guest running after completion.
- Launch paths and arguments are revalidated; timeout and cleanup behavior are demonstrated.
- Tests and logs omit secrets, raw personal paths, and proprietary guest images.

### Baseline
Patch 017 implementation commit a397c0f7b13f7da1754d228671b813c2ae739e1c and parent 79baf3102131c9fb32f5fe2bd29d3f3df1895d51 are in main history. No production runtime or Android guest is currently selected; existing candidates have unresolved license/redistribution review and host virtualization is unknown. Android guest POC remains NOT RUN.

### Status — preflight reviewed; acceptance NOT RUN
Checked on 2026-12-06. No specific Android guest/runtime has been selected and approved. Candidate license and redistribution reviews remain unresolved. In the current task execution environment, adb, emulator, sdkmanager, and avdmanager were not on PATH and were not found under the configured Android SDK roots or the standard per-user SDK location. This does not prove those tools are absent from the intended Windows host. Firmware virtualization and WHPX remain unavailable/unknown in the managed-environment evidence.

No guest start, readiness, stop, timeout, or cleanup test was run. No SDK terms were accepted, no artifact was downloaded or installed, and no boot setting was changed. Patch 018 acceptance remains incomplete. The total is 19 complete and 181 remaining.

To resume, the user must select a specific guest and provide an intended Windows test host with the guest ready. The user must review and accept any applicable terms personally. Any acquisition or installation authorization is a separate decision. Verify virtualization and the reversible start/stop plan on that host before launch. The user deferred the live guest test while repository work continues. Use Patch 019's completed measurement method for the later guest check. Patch 020 has recorded why runtime selection is deferred. Keep Patch 018 open and follow [the start and stop procedure](tests/runtime-poc/START_STOP.md) when a test guest is ready.

Work Cloud can continue repository-only work while this PC is off, but it does not establish the state of this Windows host or by itself satisfy Patch 018's guest start/stop acceptance. See HANDOVER.md.

Preflight documentation checkpoint: fb91b643a51f425bfbd27cd8edd27171b019c77c (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/fb91b643a51f425bfbd27cd8edd27171b019c77c). Parent main: da4f547e057d126abf79b1cedafda1acf60b9487.

## Patch 021 repository-only evidence gate checkpoint — 2026-12-29

Branch: `work/patch-021-runtime-evidence-gate-20261229`; PR #6: https://github.com/clawahmed-web/Android-Desktop-Lite/pull/6.

A pure evidence validator and synthetic tests have been added. It requires a pinned guest/backend pair, provenance hashes, distinct license and redistribution approvals, verified host virtualization/graphics, a performance baseline and explicit user approval. It does not start a runtime. The production provider remains BLOCKED and Patch 018 live guest acceptance remains NOT RUN. Check the Windows PowerShell 5.1 / PowerShell 7 workflow on the final source/test SHA before accepting this subtask.


## Patch 028 — matrix runner input hardening
Branch: `work/patch-028-matrix-input-guard-20270101`.
The runner now requires exactly two distinct non-empty executable names and resets the native child exit-code variable before each invocation. Static regression checks were added to RuntimeAdapter.Tests.ps1.
Implementation: `4c9c411d4a507618e1300d454e17726716e41815`; tests: `e7e248587c8433ff65054db1499ff79471f2c142`.
Exact source/test SHA `f5ef868603478e0f916e9b65906d6aa01bbe1bf9` passed GitHub Actions run [53057686873](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53057686873) on Windows PowerShell 5.1 and PowerShell 7 (both exit code 0). The simulated adapter tests passed; this is not Android guest acceptance.

## Patch 027 — local PowerShell matrix runner
Branch: `work/patch-027-powershell-matrix-runner-20270101`.
Run from the repository root on Windows:
```powershell
pwsh -NoLogo -NoProfile -File .\tests\Invoke-RuntimeAdapterMatrix.ps1
```
The script invokes `RuntimeAdapter.Tests.ps1` once through Windows PowerShell 5.1 (`powershell.exe`) and once through PowerShell 7 (`pwsh.exe`). It fails if either executable is missing or either child test process exits non-zero. This is a local runner, not a CI result. Resume by running this exact script on a Windows host and recording both interpreter results against the exact source/test SHA.

## Patch 029 — bound runtime candidate enumeration
Branch: `work/patch-029-runtime-candidate-cap-20270101`.
The adapter rejects enumeration results above 256 candidates before building normalized candidate objects. A 257-candidate simulated regression was added.
Exact source/test SHA `259738d9b5d32a3565d1fbd43f59bba8858e13c3` passed [GitHub Actions run 53060412587](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53060412587) on Windows PowerShell 5.1 and PowerShell 7.
PR [#13](https://github.com/clawahmed-web/Android-Desktop-Lite/pull/13) is unmerged. Production runtime selection and Patch 018 live guest acceptance remain blocked/NOT RUN.


## Patch 030 — streaming enumeration bound
The runtime adapter now reads at most 257 emitted candidates before rejecting over-limit enumeration. This bounds materialization even when an adapter emits a much larger pipeline. Existing 257-candidate regression covers rejection at the first over-limit item. Exact-head CI pending. No production guest selected or launched; Patch 018 remains NOT RUN.


## Continuation after Patch 031
Patch 031 adds only the candidate enumeration boundary regression and CI step. Continue the underlying Patch 021 provider selection only after the existing guest/backend licensing, Windows host virtualization and compatibility evidence gates are satisfied. Keep Patch 018 live guest acceptance NOT RUN until an approved guest and host are available. Do not treat simulated adapter CI as Android runtime proof.


## Patch 032 — runtime guest observation contract
Branch: work/patch-032-runtime-observation-contract-20270101.
Added tests/RuntimeAdapter.Observation.Tests.ps1 and the two-version matrix runner now executes all three adapter suites under both Windows PowerShell 5.1 and PowerShell 7, including matching ready/exited observations and mismatched instance rejection. The callbacks are synthetic; no Android guest was launched. Exact-head CI pending.
Resume: inspect both Windows PowerShell interpreter jobs and the observation step. Do not select or install a guest until provenance, license, redistribution and host prerequisites are approved. Patch 018 remains NOT RUN.


## Patch 034 — next safe continuation
Resume from Patch 033 branch `work/patch-033-observation-candidate-identity-20270101` and its exact test evidence. Add the next narrowly scoped runtime-adapter regression only if it closes a distinct contract gap. Keep the production guest/provider selection blocked until provenance, license, redistribution and intended Windows host evidence are complete. Patch 018 live guest acceptance remains NOT RUN; do not download/install a runtime or change host settings.


## Patch 039 — atomic host capability report output
Branch: `work/patch-039-atomic-host-report-write-20270101`.
The host probe's `-OutputPath` now writes a sibling temporary file and atomically moves/replaces the destination, cleaning temporary files in `finally`. `tests/HostProbe.Output.Tests.ps1` covers new-file creation, replacement, JSON validity and cleanup. The PowerShell matrix now runs HostProbe.Tests.ps1 and HostProbe.Output.Tests.ps1 under both Windows PowerShell 5.1 and PowerShell 7. Exact-head CI pending.
Resume: inspect both interpreter runs and repair any File.Replace compatibility issue before continuing. Do not select or install a guest; Patch 021 remains blocked and Patch 018 NOT RUN until runtime license, host readiness and user approval are documented.


## Patch 039 correction checkpoint
The initial matrix `53137426462` failed because `System.IO.File.Replace` rejected a null backup path in both PowerShell 5.1 and 7. The implementation now supplies a unique backup path and removes it with the temporary file in `finally`; the regression checks cleanup of both. Source correction: `df630b4642720ac45c8470df79fb8950285187ca`; test correction: `b4b0bcc6d86c8d6918a9539e322bc6b779d92a27`. Recheck the next exact-head matrix before acceptance.


## Patch 040 — current continuation
Branch: `work/patch-040-atomic-report-failure-cleanup-20270101`; PR #25 is open and unmerged.
The output regression now locks an existing report with `FileShare.None`, verifies that replacement fails closed, checks the previous report remains byte-for-byte unchanged, and checks temporary/backup cleanup. Exact Windows PowerShell 5.1 and PowerShell 7 matrix is pending. Do not treat this synthetic file-system test as Android guest acceptance; Patch 018 remains NOT RUN.

## Patch 043 — invalid Windows output filename regression
Branch: `work/patch-043-invalid-output-path-regression-20270101`.
The host capability output regression now covers a destination containing the invalid Windows filename character `<`. It requires a failed write, no destination file, and no leftover temporary or backup files.
Test commit: `d985386868e800b7c6a661e177ae9ddfcc1ebbbe`.
Exact-head Windows PowerShell 5.1 / PowerShell 7 CI is pending. This does not change the production Android runtime gate; Patch 018 remains NOT RUN and runtime selection remains blocked pending approved guest, licensing, redistribution and host evidence.
Resume by inspecting the exact-head matrix and correcting any failure before proceeding.

### Patch 043 verification checkpoint
Code/test SHA `d985386868e800b7c6a661e177ae9ddfcc1ebbbe` passed run [53142831844](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53142831844) on Windows PowerShell 5.1 and PowerShell 7. The final docs-updated branch HEAD must also pass before Patch 043 is accepted. Patch 018 remains NOT RUN.
