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

## Patch 022 — configured Android SDK root discovery

Implementation branch: `work/patch-022-runtime-evidence-20261229`.

- Added `src/RuntimeDiscovery/RuntimeDiscovery.psm1` with `Resolve-AndroidDesktopLiteSdkRoot`.
- Resolution order is explicit user-selected SDK root, then `ANDROID_SDK_ROOT`, then `ANDROID_HOME`.
- When both environment variables are set but point to different locations, discovery fails closed with `AMBIGUOUS_SDK_ROOT`; it does not guess or scan unrelated folders.
- Candidate paths must be absolute local drive paths, existing directories, and free of reparse points along the path.
- Added `tests/RuntimeDiscovery.Tests.ps1` for matching/conflicting variables, explicit override, missing configuration and relative-path rejection.
- This is SDK path discovery only. It does not launch Android Emulator, download an image, change Windows settings, or prove a guest can boot.
- Verification: pending exact-branch CI. Do not mark Patch 022 accepted until tests run on the branch SHA.


## Patch 023 — read-only SDK component inventory

Implementation branch: `work/patch-023-sdk-inventory-20261229`.

- Added `Get-AndroidDesktopLiteSdkInventory` to `src/RuntimeDiscovery/RuntimeDiscovery.psm1`.
- Reports presence-only states for platform-tools, platforms, build-tools, cmdline-tools and emulator.
- Does not execute SDK binaries, inspect package versions, download software, or claim guest readiness.
- Added `tests/RuntimeSdkInventory.Tests.ps1` and `patches/023.md`.
- Exact-head PowerShell and GitHub Actions verification is pending. Patch 023 is not accepted yet.
- Resume with the combined Patch 022/023 Windows test run before extending discovery.
