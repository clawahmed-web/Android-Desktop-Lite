# Cross-device handover

## Where the project lives
The source of truth is the public GitHub repository:
https://github.com/clawahmed-web/Android-Desktop-Lite

Use branch main. Start by reading AGENTS.md, PROGRESS.md, NEXT_PATCH.md, and the latest GitHub commit. Do not continue from a stale local copy.

The [patch archive](patches/README.md) links every recorded patch, the full plan, and the implementation history on GitHub. Update its status and work log when new patch evidence is published.
## Continue when this PC is off

Start a separate Work task in Cloud; this local task cannot switch execution to Cloud mid-turn. The available Default environment is ready, but this session reports no repository attached. In a new Cloud task, choose Work in → Cloud → Default environment, connect GitHub and give Codex access to `clawahmed-web/Android-Desktop-Lite`; if repository access is not offered there, create a reusable Cloud environment, select this repository, publish it, and start the task from that environment. Official instructions: [Cloud environments](https://learn.chatgpt.com/docs/environments/cloud-environments) and [Get started with Work](https://learn.chatgpt.com/docs/get-started-with-work).

Ask the Cloud task to read `AGENTS.md` in full, then `PROGRESS.md`, `NEXT_PATCH.md`, and the latest commit on `main`. Continue only in this Android Desktop Lite repository. Cloud can continue repository work while this PC is off; it does not establish this Windows host's virtualization state or satisfy Patch 018's real guest start/stop test by itself. Patch 018 is currently NOT RUN and acceptance is incomplete. The user deferred the live guest test while repository work continues.
## Verified patches
Patch 001:
144dc0255d5473fb773f405822254849e2aeaece
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/144dc0255d5473fb773f405822254849e2aeaece

Patch 002:
2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c

Patch 003:
800edaabbb5d737605cda2c788f001c7d2feeb5e
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/800edaabbb5d737605cda2c788f001c7d2feeb5e
Patch 004 implementation:
4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
Verification record and latest main before Patch 005:
085f4587b2fecb31360761cba9cd35a84b018958
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/085f4587b2fecb31360761cba9cd35a84b018958


Patch 005 implementation commit: 92142d2b31eccbd7439f4987b6998e39608fea39
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/92142d2b31eccbd7439f4987b6998e39608fea39
Latest main before Patch 006: aa2f2a6f9fa043d9f061d0fc28f65ab882d9f53a

Patch 006 implementation commit: 106eb06e7f8b9477679a1fe444d68322c3034599
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/106eb06e7f8b9477679a1fe444d68322c3034599

Patch 007 implementation commit: d2594f2a8522f1115158d0bf38beabd87930f816
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/d2594f2a8522f1115158d0bf38beabd87930f816
Verified implementation tree: 83e60a53e29f412e22976e3cf4adb8074baf230e

Patch 008 implementation commit: 531c8e9616b5f76e3766158cdda029e0ac9aebbe
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/531c8e9616b5f76e3766158cdda029e0ac9aebbe
Verified implementation tree: 50c082a41980fa5cc3acecd187a24e834c930132

## Current patch
Patches 001–017, 019, and 020 are complete. Patch 017 implementation commit: a397c0f7b13f7da1754d228671b813c2ae739e1c. Patch 018 live guest proof of concept remains NOT RUN. Patch 021 observation validation and deadlines are tested with synthetic callbacks. The Android Emulator reference inventory is tested on local fixtures. There are 19 completed patches and 181 remaining. Preflight documentation checkpoint: fb91b643a51f425bfbd27cd8edd27171b019c77c (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/fb91b643a51f425bfbd27cd8edd27171b019c77c). Parent main: da4f547e057d126abf79b1cedafda1acf60b9487.

Preflight evidence is limited to this task execution environment: adb, emulator, sdkmanager, and avdmanager were not found on PATH or in the checked standard SDK locations. This does not establish the state of the intended Windows host. No guest is selected/approved, no terms were accepted, and no boot settings changed.
## Runtime status
All four inventory entries remain unapproved for redistribution. QEMU is a backend only and requires a separate Android guest. The next test requires a specific approved guest and the intended Windows machine.

## Next patch

Verified reference preparation commit on main: [87eb301](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/87eb3010e4ef4fbeed5f77ac1636e033e1b77efa).

Verified deadline preparation commit on main: [a1d8b95](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/a1d8b95638a9985f3feb996b8d50603daa0cf7f1).

Verified preparation commit on main: [34911ff](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/34911ff3a48a3d82b6175ee223da775b96661968).

Verified Patch 020 commit on main: [33e2c08](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/33e2c08e8be23aa2ca66360120e2a5c745308f73).
Patch 018 is not complete. No approved guest is selected; test-host virtualization is unverified and all guest lifecycle checks are NOT RUN. Follow [the live test procedure](tests/runtime-poc/START_STOP.md) when the approved guest and host are ready. Patch 019's offline [measurement protocol](docs/decisions/runtime-performance-baseline.md) and calculator are complete on main at [9230f90](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/9230f90f2bf1f75426169eb10cbe902e3d74ddc8). [Patch 020's decision](docs/decisions/runtime-selection.md) defers selection. The [adapter contract](docs/decisions/runtime-adapter-contract.md) documents Patch 021's tested observations and deadline contract. If the next host already has Android Emulator and one selected AOSP x86_64 AVD, run the [reference check](docs/decisions/android-emulator-reference-check.md) to record the precise installed revisions. To finish Patch 021, choose the approved guest/backend pair and supply its real readiness and exit observations.

## Patch 021 provenance URL hardening — 2026-12-29

- Runtime evidence source now rejects HTTPS provenance URLs containing user-info credentials or fragments, in addition to requiring an absolute HTTPS URL and host.
- Added regression cases for credential-bearing and fragment-bearing URLs.
- Source commit: 0efd51a9d0db5790e081b4236f61e186c4e6219b
- Test commit: 5fc2ffb92fb0ef0cceabdc0b3747c74475ecae37
- Earlier Windows PowerShell 5.1 / PowerShell 7 CI passed on source/test/workflow SHA 6472b77131d347874126bed155e8dfc370085bf1 (run 52594655483). This later source/test change requires a fresh exact-head run.
- The evidence gate still never launches a runtime. Runtime selection remains blocked; Patch 018 live guest acceptance remains NOT RUN.

 
## Patch 021 follow-up CI result — 2026-12-29

- Windows PowerShell 5.1 and PowerShell 7 workflow run 52604911568 completed successfully on the exact source/test checkpoint 5fc2ffb92fb0ef0cceabdc0b3747c74475ecae37.
- [Run 52604911568](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/52604911568).
- The latest branch head after documentation updates is 61568d7bd8b69f16afc1ebedc7938813c2dcbf57; no new run is expected for handoff/progress-only changes.
- This validates the evidence-gate unit tests only. It does not select, install, or launch an Android guest. Patch 018 live acceptance remains NOT RUN.

## Patch 029 — runtime candidate enumeration cap
- Branch: `work/patch-029-runtime-candidate-cap-20270101`
- Exact source/test SHA: `259738d9b5d32a3565d1fbd43f59bba8858e13c3`
- PR: [#13](https://github.com/clawahmed-web/Android-Desktop-Lite/pull/13)
- Exact-head Windows matrix: [run 53060412587](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53060412587), PASS on Windows PowerShell 5.1 and PowerShell 7.
- Change: reject more than 256 adapter candidates before normalization; regression supplies 257 simulated candidates.

This validates the simulated adapter contract only. It does not prove an Android desktop guest or runtime works. Patch 018 remains NOT RUN; no runtime was selected, installed, or launched. Resume from the Patch 029 branch and keep the licensing/provenance/host approval gates closed until their evidence exists.
