# Progress

## Verified project status

- Repository: clawahmed-web/Android-Desktop-Lite
- Active branch: main
- Patch archive: [all 200 entries and verified work records](patches/README.md).
- Patch 001 commit: 144dc0255d5473fb773f405822254849e2aeaece
- Patch 001 URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/144dc0255d5473fb773f405822254849e2aeaece
- Patch 002 commit: 2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c
- Patch 002 URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c
- Patch 003 commit: 800edaabbb5d737605cda2c788f001c7d2feeb5e
- Patch 003 URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/800edaabbb5d737605cda2c788f001c7d2feeb5e
- Patch 004 verification record commit: 085f4587b2fecb31360761cba9cd35a84b018958 (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/085f4587b2fecb31360761cba9cd35a84b018958)
- Latest main head before Patch 005: 085f4587b2fecb31360761cba9cd35a84b018958
- Patch 005 main verification commit: 92142d2b31eccbd7439f4987b6998e39608fea39.
- Patch 005 implementation commit: 92142d2b31eccbd7439f4987b6998e39608fea39 (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/92142d2b31eccbd7439f4987b6998e39608fea39)
- Latest main before Patch 006: aa2f2a6f9fa043d9f061d0fc28f65ab882d9f53a
- Patch 006 implementation commit: 106eb06e7f8b9477679a1fe444d68322c3034599 (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/106eb06e7f8b9477679a1fe444d68322c3034599)
- Patch 012 implementation commit: fe14668b748dec24934f23bf1ddad82f11c4dcbb (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/fe14668b748dec24934f23bf1ddad82f11c4dcbb).
- Patch 013 implementation commit: 01d4780a5ff5dc72cd944e3709b7461644ff7f50 (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/01d4780a5ff5dc72cd944e3709b7461644ff7f50).
- Patch 018 live guest acceptance deferred. Patches 019 and 020 are complete. Patch 021 observation validation, deadlines, and the Android Emulator reference inventory are prepared. Its concrete provider is blocked pending runtime selection.
- Completed patches: 19 of 200; 181 remain.
- Before Patch 001, the repository contained only AGENTS.md and a title-only README.md; no Android implementation existed.
- Direct git clone was blocked because this environment could not resolve github.com. Local files are tested in the permitted scratch workspace; GitHub API is used for remote publication and verification.
- No code from the separate AI project was read or changed.

## Patch 001 — verified

Implemented a read-only PowerShell host capability report, tests, project specification, requirements, architecture, runtime decision record, 200-item roadmap, and handover docs.

Checks:
- pwsh -NoLogo -NoProfile -File tests/HostProbe.Tests.ps1 — PASS.
- pwsh -NoLogo -NoProfile -File tools/Get-HostCapabilities.ps1 — PASS; valid JSON.
- ROADMAP.md numbering check — PASS; 200 unique IDs from 001 through 200.

Host evidence:
- Windows version 10.0.26200, x64.
- CPU: 12th Gen Intel Core i5-12450HX; 12 logical processors.
- Physical memory: 16,873,545,728 bytes.
- adb, emulator, sdkmanager, and avdmanager not on PATH.
- Firmware virtualization, hypervisor presence, WHPX, and GPU details unknown because CIM is blocked and the WHPX query requires elevation.
- No Android guest was launched; runtime performance and app compatibility remain untested.

## Patch 002 — verified

Added the reproducible runtime proof-of-concept plan, candidate-specific provenance/license gates, a private results template, and a plan-lint test.

Checks:
- pwsh -NoLogo -NoProfile -File tests/RuntimePocPlan.Tests.ps1 — PASS.
- Actual guest POC — NOT RUN; no SDK or guest image is installed, and hypervisor state is unknown.
- No software was installed, no image downloaded, and no SDK terms were accepted.

## Patch 003 — verified

Added JSON Schema and inventory entries for Android Emulator, Bliss OS, Android-x86, and QEMU. None is approved for redistribution.

Checks:
- pwsh -NoLogo -NoProfile -File tests/LicenseInventory.Tests.ps1 — PASS.
- pwsh -NoLogo -NoProfile -File tools/Test-LicenseInventory.ps1 — PASS.

## Patch 004 — verified

Added a local-only SHA-256 verifier with match, mismatch, missing-file, invalid-digest, and read-error statuses. It does not download or alter artifacts.

- Commit: 4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
- Parent: 800edaabbb5d737605cda2c788f001c7d2feeb5e
- Verified main head: 4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
- Follow-up documentation commit: 085f4587b2fecb31360761cba9cd35a84b018958; latest main head at Patch 005 start.
- Remote tree: 36e434912519a129d182b7dc373f904493f811fb; exactly 14 changed file blobs verified against the Patch 003 tree.

Checks:
- `pwsh -NoLogo -NoProfile -File tests/ArtifactHash.Tests.ps1` — PASS.
- Command-line verifier on a temporary fixture — PASS; Match, exit code 0.
- `tests/LicenseInventory.Tests.ps1`, `tests/HostProbe.Tests.ps1`, `tests/RuntimePocPlan.Tests.ps1`, and `tools/Test-LicenseInventory.ps1` — PASS.
- Roadmap check — PASS; 200 unique patch IDs from 001 through 200.
- Runtime image verification and Android guest POC — NOT RUN; no guest/runtime image was downloaded or installed, and host virtualization remains unknown.

Changed files:
- `.gitignore`, `AGENTS.md`, `README.md`, `PROGRESS.md`, `CHANGELOG.md`, `NEXT_PATCH.md`, `HANDOVER.md`, `TEST_REPORT.md`
- `patches/003.md`, `patches/004.md`, `docs/decisions/runtime-evaluation.md`
- `src/ArtifactVerification/ArtifactHash.psm1`, `tools/Test-ArtifactHash.ps1`, `tests/ArtifactHash.Tests.ps1`

## Patch 005 — verified

Added a version 1 host capability JSON Schema, offline validator, and CLI. Unknown query results remain null with field-specific limitations; known false states and empty GPU lists remain distinct.

- Commit: 92142d2b31eccbd7439f4987b6998e39608fea39
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/92142d2b31eccbd7439f4987b6998e39608fea39
- Parent: 085f4587b2fecb31360761cba9cd35a84b018958
- Verified main head: 92142d2b31eccbd7439f4987b6998e39608fea39
- Remote tree: b508df87981d7daed1979795a681b5c89cd4a31b; exactly 14 changed file blobs verified.

Checks:
- tests/HostProbe.Tests.ps1 — PASS.
- tests/HostCapabilitiesSchema.Tests.ps1 — PASS.
- Current host report validation — PASS.
- CLI accepted the current report and rejected schemaVersion 99 with exit code 1 — PASS.
- Full, partial, empty-GPU, and unknown-GPU cases; missing fields, wrong types, extra properties, invalid timestamps, and unknowns without reasons — PASS.
- Previous Patch 001–004 regression checks — PASS.
- Roadmap numbering — PASS; 200 unique patch IDs.
- No host settings changed and no network access was used.
- Android guest POC — NOT RUN; runtime and virtualization remain unverified.

Changed files (14):
- README.md, AGENTS.md, PROGRESS.md, CHANGELOG.md, NEXT_PATCH.md, HANDOVER.md, TEST_REPORT.md, patches/005.md
- docs/schemas/host-capabilities.schema.json
- src/HostProbe/HostProbe.psm1, src/HostProbe/HostCapabilitiesValidator.psm1
- tools/Test-HostCapabilities.ps1
- tests/HostProbe.Tests.ps1, tests/HostCapabilitiesSchema.Tests.ps1

## Patch 006 — verified

Added a safe diagnostic report schema and allowlist exporter. Tool paths become detection booleans; free-form limitations and unknown source properties are excluded; unsafe labels become null and safe field identifiers.

- Commit: 106eb06e7f8b9477679a1fe444d68322c3034599
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/106eb06e7f8b9477679a1fe444d68322c3034599
- Parent / main before Patch 006: aa2f2a6f9fa043d9f061d0fc28f65ab882d9f53a
- Verified main head: 106eb06e7f8b9477679a1fe444d68322c3034599
- Remote tree: daf1a8765da995341f85f7899f9aa11136429066; exactly 13 changed file blobs verified.

Checks:
- tests/SafeDiagnosticReport.Tests.ps1 — PASS.
- All Patch 001–005 regression tests — PASS.
- Actual host capability report converted to safe JSON without filesystem path markers — PASS.
- Sensitive names, credentials, APK data, paths, and tool locations did not appear in output — PASS.
- CLI refused input overwrite and UNC paths; source hash stayed unchanged — PASS.
- Roadmap numbering — PASS; 200 unique patch IDs.
- No host settings changed and no network access was used by the exporter.
- Android guest POC — NOT RUN; runtime and virtualization remain unverified.

Changed files (13):
- .gitignore, README.md, AGENTS.md, PROGRESS.md, CHANGELOG.md, NEXT_PATCH.md, HANDOVER.md, TEST_REPORT.md, patches/006.md
- docs/schemas/safe-diagnostic-report.schema.json
- src/SafeDiagnostics/SafeDiagnosticReport.psm1
- tools/New-SafeDiagnosticReport.ps1
- tests/SafeDiagnosticReport.Tests.ps1

## Patch 007 — verified

Added a Windows host baseline checker with six pass/fail/unknown checks. Numeric RAM and storage thresholds, supported CPU examples, and Windows requirements are labeled as an Android Studio/Emulator reference profile; they are not product-wide requirements. Added an optional, backward-compatible Windows system-volume free-space measurement to host report schema version 1.

- Implementation commit: d2594f2a8522f1115158d0bf38beabd87930f816
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/d2594f2a8522f1115158d0bf38beabd87930f816
- Parent: 1b9042ec52be1ae5fe3e3210de4bc04dee9a3589
- Verified main head at implementation: d2594f2a8522f1115158d0bf38beabd87930f816
- Tree: 83e60a53e29f412e22976e3cf4adb8074baf230e; exactly 14 changed file blobs verified against the parent tree.
- Test commands and live host result are recorded in TEST_REPORT.md.
- Runtime guest proof of concept remains NOT RUN.

## Patch 011 — verified

Added a strict manifest schema, validator, CLI, and synthetic guest/backend example. License review and redistribution status remain in the existing license inventory and are not encoded as approvals in the manifest.

- Implementation commit: 788d0ca60dba2d264f86f2f9aab2148c3386ee79
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/788d0ca60dba2d264f86f2f9aab2148c3386ee79
- Parent: 656b233606cfb4794f4865c5d30e68b3521baa96
- Tree: e55c8acc0314ce25fc71f38a32b698a5be60066b; exactly seven added paths, all remote blob hashes match uploaded content.
- Checks: all ten tests/*.Tests.ps1 scripts PASS; tools/Test-LicenseInventory.ps1 PASS; tools/Test-RuntimeManifest.ps1 PASS on the synthetic example; roadmap check PASS with 200 unique IDs.
- No candidate was selected, downloaded, installed, or launched. Android guest POC remains NOT RUN.
## Patch 010 — verified

Added a version 1 adapter callback contract for enumeration, capability reporting, start, and stop. The adapter emits stable states and failure codes, identifies simulation results, and prevents backend-only targets from starting or stopping as Android guests. The fake adapter is the only implementation exercised; no production runtime exists.

- Implementation commit: 9c11909f8a2a27c048a414e36b5448c65033a651
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/9c11909f8a2a27c048a414e36b5448c65033a651
- Parent: 5ec31fc16003918f77e350820f9449b6367c0c8b
- Tree: ecb94095bf01314e18086a74bb04686ae637a92a; exactly four added paths, all remote blob hashes match uploaded content.
- Checks: all nine tests/*.Tests.ps1 scripts PASS; tools/Test-LicenseInventory.ps1 PASS for four unapproved entries; roadmap check PASS with 200 unique IDs.
- Runtime guest POC: NOT RUN. No runtime/image download, SDK acceptance, Windows setting change, or real process launch occurred.
## Patch 009 — verified

Added an official-source comparison and qualitative scorecard for the four recorded runtime candidates. Runtime selection and redistribution remain unapproved; the Android guest POC remains NOT RUN.

- Implementation commit: af5ff8a1ee09d9d49f7bb39ecdf217df32e96171
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/af5ff8a1ee09d9d49f7bb39ecdf217df32e96171
- Parent: e36f9a79c498324919f2b7a7af37fe52e11eafec
- Tree: 8447db1cb8865851ad5fbea70a07799c61846fe3; exactly five added or changed paths. All five remote blob SHAs matched uploaded content.
- Checks: all eight tests/*.Tests.ps1 scripts PASS; tools/Test-LicenseInventory.ps1 PASS for 4 unapproved entries; roadmap check PASS with 200 unique IDs.
- Research only: no runtime downloaded, installed, launched, or licensed for redistribution. Managed-host virtualization evidence remains QUERY_FAILED / ACCESS_DENIED as recorded by Patch 008.
## Patch 008 — verified

Improved read-only firmware virtualization, hypervisor, and Windows Hypervisor Platform reporting. Confirmed true/false values remain distinct; unavailable fields now use stable field-specific reason codes without exposing provider messages.

- Implementation commit: 531c8e9616b5f76e3766158cdda029e0ac9aebbe
- URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/531c8e9616b5f76e3766158cdda029e0ac9aebbe
- Parent: 139688ee95cb067af594ea5af9518f9e97b54ecc
- Verified main head at implementation: 531c8e9616b5f76e3766158cdda029e0ac9aebbe
- Tree: 50c082a41980fa5cc3acecd187a24e834c930132; exactly 4 changed file blobs verified against the parent tree.
- All eight regression/validation scripts passed.
- Current managed host reports QUERY_FAILED for CIM virtualization queries and ACCESS_DENIED for WHPX; actual states remain unknown.
- Runtime guest proof of concept remains NOT RUN.

## Patch 013 — verified

Defined separate logical roots for shared immutable system images, isolated per-instance persistent user data, per-instance disposable cache, and user-owned backups. Mapped the roots across installed, portable program, and full portable modes without assuming drive letters. Documented permissions, low-space and interrupted-write handling, removable-drive loss, and backup/restore boundaries.

- Implementation commit: 01d4780a5ff5dc72cd944e3709b7461644ff7f50; parent: 1c2ffe8b79f8c3a46d5ce4c3470fb69decba0bec.
- Remote comparison found exactly four changed paths; all four remote blob hashes matched.
- All 12 tests/*.Tests.ps1 scripts passed. License inventory, synthetic manifest CLI, and 200 unique roadmap IDs passed.
- Design only: no folders were created, no user files changed, no data was migrated, and Android guest POC remains NOT RUN.

## Patch 012 — verified

Added an offline acquisition review and explicit confirmation gate. The review displays exact guest and dependency metadata, provenance links, SHA-256, and current license inventory statuses. Current candidates are blocked; no transfer provider exists.

- Implementation commit: fe14668b748dec24934f23bf1ddad82f11c4dcbb; parent: f7138824e525d1e519d672ace5266128b8d5524c.
- Remote comparison found exactly five changed paths; all five remote blob hashes matched the uploaded files.
- All 11 tests/*.Tests.ps1 scripts passed. License inventory, synthetic manifest CLI, and 200 unique roadmap IDs passed.
- No network request, artifact transfer, install, SDK terms acceptance, or guest launch occurred. A separately trusted digest is documented as a prerequisite for any future real provider, not implemented here.

## Patch 017 — verified

Added a pure startup-diagnostic mapper that converts known failure codes into stable categories, generic user-facing messages, and actionable next steps. Unknown codes map to one safe generic result; malformed inputs and extra properties fail closed without echoing their content.

- Implementation commit: a397c0f7b13f7da1754d228671b813c2ae739e1c (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/a397c0f7b13f7da1754d228671b813c2ae739e1c).
- Parent: 79baf3102131c9fb32f5fe2bd29d3f3df1895d51; tree: 1ba4ce09ddc252826407b146e3e12fdda14f423a.
- Remote comparison found exactly five changed paths and all five remote blob hashes matched the tested local files.
- All 16 `tests/*.Tests.ps1` scripts passed, including known/unknown mappings, actionable guidance, malformed/sensitive inputs, and no-process/no-network source checks.
- `tools/Test-LicenseInventory.ps1`, synthetic manifest CLI, and 200-ID roadmap check passed.
- No process, network request, runtime, or Android guest was used. Android guest POC remains NOT RUN.

## Patch 016 — verified

Added an offline ADB endpoint policy validator. It requires explicit user selection and accepts only numeric IPv4/IPv6 loopback endpoints with valid ports; it rejects remote, wildcard, hostname, malformed, and unselected inputs. It never queries an endpoint or scans the network.

- Implementation commit: 68872518d64640c13d2358ae4c0f1f9150f7581c (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/68872518d64640c13d2358ae4c0f1f9150f7581c).
- Parent: def6b93745640df31ffe7e3b569d978efa118dc6; tree: 1007697874235a388a70f30d2bb68a3ae77ec54b.
- Remote comparison found exactly five changed paths and all five remote blob hashes matched the tested local files.
- All 15 `tests/*.Tests.ps1` scripts passed, including `tests/AdbDiscovery.Tests.ps1` for IPv4/IPv6 loopback, selection, normalization, wildcard/remote/DNS/port rejection, and no-query results.
- `tools/Test-LicenseInventory.ps1`, synthetic manifest CLI, and 200-ID roadmap check passed.
- No DNS lookup, endpoint query, process launch, ADB command, network scan, or Android guest was used. Android guest POC remains NOT RUN.

## Patch 015 — verified

Added a pure in-memory lifecycle model with explicit start, running, stop-requested, stopped, and failed states. Start and stop outcomes are injected as simulation inputs; every result is marked simulation-only and says no process started or stopped.

- Implementation commit: 642d8c3b7912fc1cc04e583afb4958e8d5d729b0 (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/642d8c3b7912fc1cc04e583afb4958e8d5d729b0).
- Parent: 2ae9bdf6ccad2dd779895a512eb1553477ca5796; tree: 5dd54e6f70573a028b8222c54e204e0496422425.
- Remote comparison found exactly five changed paths and all five remote blob hashes matched the tested local files.
- All 14 `tests/*.Tests.ps1` scripts passed, including `tests/RuntimeLifecycle.Tests.ps1` for transitions, simulated failures, recovery, invalid/repeated operations, unknown IDs, and instance isolation.
- `tools/Test-LicenseInventory.ps1`, the synthetic `tools/Test-RuntimeManifest.ps1` CLI, and the 200-ID roadmap check passed.
- No process, network request, filesystem operation, runtime, or Android guest was started. Android guest POC remains NOT RUN.

## Patch 014 — verified

Added launch-argument validation for the runtime boundary. Invalid paths and unsupported arguments are rejected before a process can start.

- Implementation commit: e84c8b4c09f0073c978f6e341a809ebc6e147d35.
- Documentation follow-up: 2ae9bdf6ccad2dd779895a512eb1553477ca5796.
- All 13 test scripts, the inventory and manifest checks, and the 200-ID roadmap check passed.
- No Android guest was launched.

## Patch 018 — preflight reviewed; acceptance NOT RUN

Preflight documentation checkpoint: fb91b643a51f425bfbd27cd8edd27171b019c77c (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/fb91b643a51f425bfbd27cd8edd27171b019c77c). Parent main: da4f547e057d126abf79b1cedafda1acf60b9487.
On 2026-12-06, a read-only tool-presence check in this task execution environment found adb, emulator, sdkmanager, and avdmanager absent from PATH and the checked Android SDK locations. This is limited evidence about the task environment, not a conclusion about the intended Windows host. No guest/runtime is selected or approved; candidate license and redistribution reviews remain unresolved, and managed-environment virtualization evidence is unknown/unavailable.

Guest start/readiness/stop/timeout/cleanup checks: NOT RUN. No terms were accepted, no artifact downloaded or installed, and no boot settings changed. Patch 018 is incomplete. The user deferred the live guest test and requested that work continue. The [start and stop procedure](tests/runtime-poc/START_STOP.md) and private evidence template are ready. Patch 019 measurement preparation proceeded independently.

## Patch 019 — verified offline

Defined cold and warm boot, normalized idle CPU, summed working set, and frame timing in the [performance protocol](docs/decisions/runtime-performance-baseline.md). Added a private worksheet and a PowerShell summary calculator that accepts recorded numeric samples and rejects invalid or insufficient captures. 17 PowerShell regression scripts passed, including the baseline calculator and worksheet checks. Real guest measurements are NOT RUN. Patch 018 preparation commit: 592ffb20d1a13506ee726383e495e8a74e33dc55. Verified main implementation commit: [9230f90](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/9230f90f2bf1f75426169eb10cbe902e3d74ddc8).

## Patch 020 — selection gate recorded

Verified Patch 020 commit on main: [33e2c08](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/33e2c08e8be23aa2ca66360120e2a5c745308f73).

The [runtime selection decision](docs/decisions/runtime-selection.md) is DEFERRED for the four recorded entries. It records candidate-specific reasons, the evidence required to reopen the decision, and the condition for implementing Patch 021. The decision check and all 18 PowerShell regression scripts passed. Guest and performance checks remain NOT RUN. Next action follows the deferred Patch 018 procedure once a specific guest and Windows test host are available.

## Patch 021 — adapter preparation verified offline

Verified preparation commit on main: [34911ff](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/34911ff3a48a3d82b6175ee223da775b96661968).

The [adapter contract](docs/decisions/runtime-adapter-contract.md) now requires Runtime-mode start and stop to confirm Android readiness and process exit for the selected guest and launch session. It rejects missing, malformed, stale, and inconclusive observations and keeps existing simulation and query behavior. The targeted test and all 19 PowerShell test scripts passed. The production provider and actual Android test remain pending. Patch 021 is incomplete. 19 of 200 patches are complete and 181 remain.

### Patch 021 deadline preparation

Verified deadline preparation commit on main: [a1d8b95](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/a1d8b95638a9985f3feb996b8d50603daa0cf7f1).

Added separate monotonic deadlines for Runtime-mode start and stop. Pending reports are checked again within the remaining time. A late confirmation returns `OBSERVATION_TIMEOUT` with unknown state. Startup diagnostics tell the user to check the selected instance before retrying. All 19 PowerShell scripts passed. The provider and live guest checks remain pending.

### Patch 021 Android Emulator reference preparation

Verified reference preparation commit on main: [87eb301](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/87eb3010e4ef4fbeed5f77ac1636e033e1b77efa).

The [reference check](docs/decisions/android-emulator-reference-check.md) reads installed emulator, platform tools, and AOSP x86_64 image metadata for one explicitly chosen SDK and AVD. All 20 PowerShell scripts passed. The temporary junction check was denied by the task host. A separate read-only check rejected an existing Windows reparse point. The checked SDK location on the task host was absent. The user's Windows test host, actual guest boot, and production runtime selection remain pending.


## Patch 021 — repository-only runtime evidence gate (2026-12-29)

- Added `src/RuntimeEvidence/RuntimeEvidence.psm1` with a pure fail-closed evidence validator for a proposed guest/backend pair.
- Requires pinned versions, distinct IDs, non-placeholder SHA-256 digests, HTTPS provenance, separate license and redistribution approvals, verified host hypervisor/graphics, a captured performance baseline, and explicit user approval.
- The function never starts a process and always returns `mayStartRuntime = false`.
- Added `tests/RuntimeEvidenceGate.Tests.ps1` and Windows PowerShell 5.1 / PowerShell 7 CI workflow `.github/workflows/runtime-evidence-gate.yml`.
- PR #6: https://github.com/clawahmed-web/Android-Desktop-Lite/pull/6 (open, draft, unmerged).
- Implementation and test source committed; Windows workflow pending at the time of this status update. No runtime is selected, installed or launched. Patch 018 live guest acceptance remains NOT RUN; Patch 021 production provider remains BLOCKED.
- Resume: inspect the exact-SHA Windows matrix result, fix any failure, then keep runtime selection deferred until a real guest/backend pair and required approvals/host measurements exist.

 
## Patch 021 — provenance URL hardening follow-up — 2026-12-29

- The fail-closed evidence validator now rejects provenance URLs containing embedded user-info credentials or fragments.
- Added regression cases for both conditions.
- Source commit: 0efd51a9d0db5790e081b4236f61e186c4e6219b.
- Test commit: 5fc2ffb92fb0ef0cceabdc0b3747c74475ecae37.
- Windows matrix run 52604911568 is in progress for the source/test checkpoint; do not mark this follow-up passed until it completes.
- The later handoff-only commit is 1f7eff0232a66b24db95d7a44f93a58bab82a92c.
- Runtime selection remains deferred; no guest is installed or launched and Patch 018 acceptance remains NOT RUN.


## Patch 027 — explicit local PowerShell matrix runner (source added; execution pending)
- Added `tests/Invoke-RuntimeAdapterMatrix.ps1` to invoke the Patch 026 RuntimeAdapter regression suite in both `powershell.exe` (Windows PowerShell 5.1) and `pwsh.exe` (PowerShell 7).
- The runner requires both executables by default, records missing/failed/pass states, and exits non-zero if either interpreter is missing or the test suite fails.
- Exact branch: `work/patch-027-powershell-matrix-runner-20270101`.
- Base Patch 026 head: `f611ee1a0b9a59fde1d9d2ebb60683b1e4c3d4eb`.
- No PowerShell execution or GitHub Actions result is claimed for this runner. The managed Linux execution host has neither `pwsh` nor `powershell`; Windows PowerShell 5.1 and PowerShell 7 must still be exercised on a Windows runner/host.
- Runtime selection remains deferred; no guest was installed or launched and no host settings were changed.
