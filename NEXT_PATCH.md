# Next patch

## Patch 017 — runtime diagnostic codes

### Goal
Map startup failure conditions to stable diagnostic codes and a clear next action without starting a runtime or process.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Define a versioned diagnostic input and output contract with stable codes and generic user-facing messages.
3. Map known startup conditions to actionable guidance; unknown codes must fail safely with a generic next step.
4. Never copy raw exception text, full paths, credentials, or other user data into diagnostics.
5. Implement the mapper as a pure function with offline tests for known, unknown, malformed, and sensitive inputs.
6. Keep Patch 017 free of process launch, network, runtime, and Android guest behavior.

### Acceptance criteria
- Each supported startup failure has a stable code and human-readable next action.
- Unknown and malformed inputs return safe generic diagnostics.
- Tests prove raw exception details and sensitive data are not emitted.
- All regression tests, validation CLIs, and the 200-ID roadmap check pass.

### Baseline
Patch 016 implementation commit 68872518d64640c13d2358ae4c0f1f9150f7581c and parent def6b93745640df31ffe7e3b569d978efa118dc6 are in main history. Read latest main before editing. No endpoint has been queried; no production ADB or Android guest exists. Android guest POC remains NOT RUN.

### Status
Ready to begin after verifying latest main and re-reading the project instructions.
