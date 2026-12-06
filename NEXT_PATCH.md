# Next patch

## Patch 015 — runtime process lifecycle model

### Goal
Model start, running, stop-requested, stopped, and failed runtime states without launching a real process or Android guest.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Define allowed and rejected lifecycle transitions, including repeated start/stop requests and failure recovery.
3. Implement a pure in-memory lifecycle state machine with stable result codes and no operating-system process calls.
4. Add simulation-only tests for start, running, stop-requested, stopped, failed, invalid transitions, and retry/reset behavior.
5. Verify the module contains no process launch, network, or guest runtime implementation.
6. Keep Patch 015 offline; do not select a runtime or start/stop a real process.

### Acceptance criteria
- Lifecycle states and transitions are explicit and unit tested.
- Invalid transitions fail with stable codes and do not alter unrelated instance state.
- Simulated outcomes never claim a real process started or stopped.
- All regression tests, validation CLIs, and the 200-ID roadmap check pass.

### Baseline
Patch 014 implementation commit e84c8b4c09f0073c978f6e341a809ebc6e147d35 and its verified parent 04647867beeaa974b8511eecbd020ddb8765529d are in main history. Read latest main before editing. No runtime has been selected and no production process adapter exists; Android guest POC remains NOT RUN.

### Status
Ready to begin after verifying latest main and re-reading the project instructions.
