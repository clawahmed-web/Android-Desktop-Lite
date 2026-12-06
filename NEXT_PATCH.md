# Next patch

## Patch 008 — virtualization and WHPX probe improvements

### Goal
Make the read-only host report distinguish confirmed virtualization states from values unavailable because a management query failed or required elevation.

### Tasks
1. Re-read AGENTS.md, PROGRESS.md, and this file from the latest main head.
2. Review the current firmware virtualization, hypervisor-present, and Windows Hypervisor Platform queries.
3. Preserve true, false, unavailable, and query-failure distinctions without enabling features or changing firmware.
4. Add deterministic fixtures for available, disabled, and unavailable states, including limited-permission behavior.
5. Keep safe diagnostic export free of raw paths and free-form query details.

### Acceptance criteria
- Known true and false values remain distinct from unavailable values.
- Query failures are represented with stable field-specific reasons and do not become false.
- The probe changes no host settings and makes no network requests.
- Patch 001–007 regression checks pass.

### Current baseline evidence
The Patch 007 live baseline result had known Windows version, x64 architecture, CPU family, and physical memory. Firmware virtualization and Windows system-volume free space were UNKNOWN in this managed execution environment. These observations do not describe the user's personal PC. The Android guest proof of concept remains NOT RUN.

### Status
Ready to begin from the newest main commit. Patch 007 implementation commit d2594f2a8522f1115158d0bf38beabd87930f816 was verified on main with exactly 14 changed blobs.
