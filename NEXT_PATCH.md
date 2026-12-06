# Next patch

## Patch 010 — runtime adapter contract

### Goal
Add the smallest testable runtime boundary for discovery, start, stop, and capability reporting without selecting or launching a real Android runtime.

### Tasks
1. Re-read AGENTS.md, PROGRESS.md, ROADMAP.md, and the current runtime decision documents from latest main.
2. Inspect existing src and tests so the contract fits current PowerShell conventions without replacing project work.
3. Define adapter request/result shapes, stable operation states, and clear error reporting; reject invalid transitions and missing candidates.
4. Implement a fake adapter for tests only. It must simulate enumerate, start, stop, and capability responses and must not report fake success as a real guest launch.
5. Add tests for supported flow, unknown candidate, start/stop failure, repeated operations, and capability values; preserve runtime POC NOT RUN.
6. Update project architecture, patch record, regression report, and cross-device continuation files.

### Acceptance criteria
- The contract and fake adapter are covered by passing tests.
- Enumerate, start, stop, and capability reporting are independently testable.
- Invalid inputs and failed operations return stable, explicit outcomes.
- No real runtime, image, download, SDK acceptance, Windows setting change, or launch occurs in Patch 010.
- Existing Patch 001–009 tests and license inventory checks pass.

### Baseline
Patch 009 implementation commit af5ff8a1ee09d9d49f7bb39ecdf217df32e96171 is in main history. The latest main may include a subsequent documentation handover commit; inspect the current remote head before editing. Four runtime candidates remain unapproved, and the Android guest POC remains NOT RUN.

### Status
Ready to begin. Preserve the existing project and keep Android guest, license, and redistribution gates explicit.