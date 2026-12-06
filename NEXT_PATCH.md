# Next patch

## Patch 016 — ADB discovery policy

### Goal
Define a safe discovery policy that queries only a user-selected local Android guest endpoint and never scans the host or network.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Define the accepted local endpoint format and require an explicit user selection before any future query.
3. Reject wildcard, non-loopback, remote, malformed, and unselected endpoints with stable result codes.
4. Implement the policy as a pure validator or simulation-only contract; do not open sockets or invoke ADB in Patch 016.
5. Add offline tests for accepted loopback inputs, rejected remote/wildcard inputs, and missing consent/selection.
6. Keep the module free of process, network, and host/LAN scanning APIs.

### Acceptance criteria
- Only an explicitly selected local loopback guest endpoint can pass policy validation.
- No host or network scan occurs, and no endpoint is contacted by this patch.
- Rejected inputs have stable codes and do not reveal local account data.
- All regression tests, validation CLIs, and the 200-ID roadmap check pass.

### Baseline
Patch 015 implementation commit 642d8c3b7912fc1cc04e583afb4958e8d5d729b0 and its parent 2ae9bdf6ccad2dd779895a512eb1553477ca5796 are in main history. Read latest main before editing. The lifecycle model is simulation-only; there is no production process adapter or Android guest. Android guest POC remains NOT RUN.

### Status
Ready to begin after verifying latest main and re-reading the project instructions.
