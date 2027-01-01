## Patch 049 — publication cleanup error precedence
- Added a cleanup-aware publication wrapper that attempts both temporary and backup artifact deletion.
- Preserves the original publication error when cleanup also fails; reports cleanup-only errors after attempting both deletions.
- Deterministic callback regressions passed on exact-head Windows PowerShell 5.1 / PowerShell 7 CI run 53167475898.

# Changelog

## Patch 021 preparation — installed Android Emulator inventory

- Added a read-only Windows check for the emulator, platform tools, and one AOSP x86_64 AVD.
- Added tests for package metadata, missing files, unsupported paths or image configurations, and sanitized reporting.
- All 20 test scripts passed. The temporary junction scenario was blocked by the host. A separate read-only reparse point check passed.

## Patch 021 preparation — readiness and exit deadlines

- Added separate startup and shutdown deadlines and bounded checks for pending observations.
- Added stable timeout reporting and startup guidance to check the selected instance before retrying.
- All 19 test scripts passed. Android guest checks remain deferred.

## Patch 021 preparation — start and stop confirmations

- Runtime-mode transitions require an observation tied to the selected guest and launch session.
- Added synthetic callback tests for matching, missing, stale, malformed, and inconclusive observations.
- All 19 PowerShell scripts passed. The selected provider and live acceptance are pending.

## Patch 020 — runtime selection gate
- Documented the reasons for deferring selection and the checks needed to reopen it.
- Added a consistency check between the decision and the four current inventory entries.
- All 18 PowerShell regression scripts passed. Patch 021 awaits runtime selection.

## Patch 019 — runtime performance baseline
- Defined cold boot, warm reboot, idle CPU and working set, and frame presentation timing.
- Added the private measurement worksheet and PowerShell summary calculator. 17 PowerShell regression scripts passed, including the baseline calculator and worksheet checks.
- Guest performance measurements remain NOT RUN. Verified main implementation: [9230f90](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/9230f90f2bf1f75426169eb10cbe902e3d74ddc8).

## Patch 018 — preflight checkpoint (incomplete)
- Added a bounded live start/stop procedure and a private result template for instance ownership, readiness, graceful stop, timeout, cleanup, and before/after boot comparison. Procedure lint passed. Live acceptance is deferred and NOT RUN.
- No guest/runtime is selected; license/redistribution approval and intended-host virtualization remain unresolved.
- No code or host settings changed; no terms accepted and no artifact downloaded or installed.
- Patch 018 remains open pending live guest acceptance.
- Preflight documentation checkpoint: fb91b643a51f425bfbd27cd8edd27171b019c77c (https://github.com/clawahmed-web/Android-Desktop-Lite/commit/fb91b643a51f425bfbd27cd8edd27171b019c77c). Parent main: da4f547e057d126abf79b1cedafda1acf60b9487.

## Patch 017 — runtime diagnostic codes
- Added a pure mapper from known startup failure codes to stable diagnostic categories and human-readable next actions.
- Unknown codes return one generic result; malformed requests and extra properties fail safely without echoing input.
- All 16 test scripts, license inventory, manifest CLI, and 200-ID roadmap check passed.
- Implementation commit a397c0f7b13f7da1754d228671b813c2ae739e1c is verified on main; all five changed file blobs matched. No process or runtime was started.

## Patch 016 — ADB discovery policy
- Added offline validation for explicitly user-selected numeric IPv4/IPv6 loopback endpoints and valid ports.
- Rejected wildcard, remote, DNS-name, malformed, invalid-port, and unselected inputs with stable codes.
- All 15 test scripts, license inventory, manifest CLI, and 200-ID roadmap check passed.
- Implementation commit 68872518d64640c13d2358ae4c0f1f9150f7581c is verified on main; five changed file blobs matched. No endpoint was queried and no network scan occurred.

## Patch 015 — runtime lifecycle model
- Added an in-memory lifecycle model for start, running, stop-requested, stopped, and failed states, including explicit simulated outcomes and failure recovery.
- Repeated and invalid transitions preserve state; separate case-sensitive instance IDs remain isolated.
- All 14 test scripts, license inventory, manifest CLI, and 200-ID roadmap check passed.
- Implementation commit 642d8c3b7912fc1cc04e583afb4958e8d5d729b0 is verified on main; all five changed file blobs matched. No process or Android guest was started.

## Patch 014 — runtime launch argument validation
- Added pure validation for local runtime and guest paths, root containment, request shape, and exact approved argument tokens.
- Rejected traversal, network/device namespaces, reparse points, and unsupported tokens before any process-start boundary.
- All 13 test scripts, license inventory, synthetic manifest CLI, and 200-ID roadmap check passed.
- Implementation commit e84c8b4c09f0073c978f6e341a809ebc6e147d35 is verified on main; five changed file blobs matched. No process or Android guest was started.

## Patch 013 — guest storage layout design
- Defined distinct logical roots for immutable runtime images, isolated per-instance user data, disposable per-instance cache, and user-owned backups.
- Mapped installed, portable program, and full portable modes without fixed drive letters.
- Documented permissions, low-space and interrupted-write behavior, removable-drive loss, and backup/restore boundaries.
- Added an offline documentation contract test; all 12 test scripts, license inventory, manifest CLI, and roadmap numbering passed.
- Implementation commit 01d4780a5ff5dc72cd944e3709b7461644ff7f50 is verified on main; no data was migrated and Android guest POC remains NOT RUN.


# Patch 012 — opt-in runtime artifact acquisition design
- Added an offline selection review that lists guest/backend identity, dependency links, pinned metadata, provenance references, and license-inventory statuses.
- Added explicit confirmation and decline gates plus blocked, provider-unavailable, and simulation-only states; no production transfer or process APIs are present.
- Added tests for missing selection, inventory gates, mismatched license references, modified reviews, failure/decline behavior, and unchanged input files.
- All 11 test scripts, license inventory validation, synthetic manifest validation, and the 200-ID roadmap check passed.
- Implementation commit fe14668b748dec24934f23bf1ddad82f11c4dcbb is verified on main; Android guest POC remains NOT RUN.

## Patch 011 — runtime manifest format
- Added a strict, versioned JSON Schema and PowerShell validator for guest/backend artifact metadata.
- Pinned component version, architecture, HTTPS source/download/license references, SHA-256, and dependency IDs.
- Kept license approval in the existing license inventory; the manifest contains references only.
- Added a reserved-domain synthetic example and negative validation tests.
- All ten test scripts, both inventory/manifest CLI checks, and 200 roadmap IDs passed.
- Implementation commit 788d0ca60dba2d264f86f2f9aab2148c3386ee79 is verified on main.

## Patch 010 — runtime adapter contract
- Added a version 1 callback interface for runtime enumeration, capabilities, start, and stop.
- Normalized stable result codes/states, rejected malformed responses and invalid transitions, and kept raw adapter errors out of results.
- Marked simulated outcomes explicitly and rejected backend-only targets for Android guest start/stop.
- All nine regression scripts, inventory validation, and roadmap numbering passed; no real guest was launched.
- Implementation commit 9c11909f8a2a27c048a414e36b5448c65033a651 is verified on main.

## Patch 009 — runtime candidate comparison
- Added a dated, source-linked scorecard for Android Emulator, Bliss OS, Android-x86, and QEMU.
- Separated backend capability from Android guest availability and recorded unknowns for untested host behavior, security, and graphics.
- Updated the four-entry runtime inventory without approving a license or redistribution.
- All eight regression scripts, the inventory validator, and 200-ID roadmap check passed.
- Implementation commit af5ff8a1ee09d9d49f7bb39ecdf217df32e96171 is verified on main; Android guest POC remains NOT RUN.

## Patch 008 — virtualization query reason codes
- Kept known true/false firmware and hypervisor values distinct from null/unavailable results.
- Added stable field-specific reason codes for access denial, query failure, no returned value, and unsupported query tooling.
- Omitted raw provider exception text and kept reason details out of safe diagnostic exports.
- Implementation commit 531c8e9616b5f76e3766158cdda029e0ac9aebbe is verified on main.

## Patch 007 — Windows host baseline checker
- Added six pass/fail/unknown checks for Windows version, x64 architecture, CPU family/generation, firmware virtualization, memory, and Windows system-volume free space.
- Added a backward-compatible optional free-space measurement to host report schema version 1.
- Kept all external numeric and CPU values labeled as Android Studio/Emulator reference values; no universal Android Desktop Lite hardware minimum was introduced.
- Added complete, failing, unknown, legacy-report, CPU-generation, CLI, and no-mutation tests.
- Implementation commit d2594f2a8522f1115158d0bf38beabd87930f816 is verified on main.

## Patch 006 — Safe diagnostic report
- Added an explicit field allowlist and versioned report schema.
- Converted tool paths to detected flags, omitted raw limitations and unknown source properties, and redacted unsafe labels.
- Added CLI guards against network paths and input overwrite plus sensitive redaction fixtures.
- Commit 106eb06e7f8b9477679a1fe444d68322c3034599 is verified on main.



## Patch 005 — Versioned capability reports
- Added the version 1 host report schema and a local validator.
- Unknown capabilities remain null and require field-specific limitations; confirmed false values stay false.
- Added tests and a CLI check for complete, partial, and invalid reports.
- Commit 92142d2b31eccbd7439f4987b6998e39608fea39 is verified on main.


## Patch 004 — Local artifact SHA-256 verifier
- Added local digest verification with distinct match, mismatch, missing-file, invalid-digest, and read-error statuses.
- Added tests proving case-insensitive digest matching and that the artifact is not modified.
- Added ignore rules for temporary test fixtures and local host reports.
- The verifier does not download or establish the trustworthiness or licensing of an artifact.
- Commit `4799dd1b31974f2e35ab70d1db1dd9a0d73f2151` is verified on `main`.

## Patch 003 — Runtime component license inventory
- Added a JSON schema and inventory for Android Emulator, Bliss OS, Android-x86, and QEMU.
- Added a validator that requires source and license references and blocks approval while license review or proprietary-component inventory is incomplete.
- Added tests for missing fields, duplicate IDs, non-HTTPS provenance, and unsafe approval.
- Commit 800edaabbb5d737605cda2c788f001c7d2feeb5e is verified on main.

## Patch 002 — Runtime proof-of-concept plan
- Added a repeatable manual test plan and result template for guest boot, acceleration, ADB, input, display, network, and persistence.
- Added a documentation validation test.
- No runtime was installed or tested; SDK terms remain for the user to accept directly if they choose that path.
- Commit 2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c is verified on main.

## Patch 001 — Foundation and runtime evaluation
- Added a read-only Windows capability report with explicit unknown values.
- Added tests for JSON shape, field mapping, and unavailable values.
- Added project requirements, architecture, runtime evaluation, handover docs, and a numbered 200-patch plan.
- Commit 144dc0255d5473fb773f405822254849e2aeaece is verified on main.


## Patch 050 — report write failure preservation
- Added a deterministic partial-write IOException regression.
- Verifies the primary write error remains visible, the existing report destination remains unchanged, and temporary/backup artifacts are cleaned.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending; synthetic filesystem only.


## Patch 051 — preserve successful publication when backup cleanup fails
- Added a deterministic regression in which publication writes the new destination and a backup, then backup deletion throws an injected UnauthorizedAccessException.
- Requires the cleanup error to remain visible, the temporary artifact to be removed, and the newly published destination to remain unchanged (no rollback).
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI pending.
- Synthetic local files only; Patch 018 remains NOT RUN.


## Patch 051 CI correction
- First run `53170416601` failed because the new regression block was placed after the harness `finally` cleanup and therefore attempted to write into an already deleted temp directory.
- Moved the regression inside the protected test scope before final cleanup. Re-run exact-head Windows PowerShell 5.1 / PowerShell 7 matrix required.
