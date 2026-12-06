# Next patch

## Patch 014 — runtime launch argument validation

### Goal
Validate a complete runtime launch request before any process-start code can receive it. No runtime is selected or launched in this patch.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Define an explicit request contract for runtime root, executable path, working directory, guest image path/root, and argument tokens.
3. Canonicalize paths and reject relative, missing, network, device-namespace, traversal, and out-of-root paths. Verify executable and image files are under their separately selected roots.
4. Accept arguments only as separate tokens from a caller-supplied, adapter-approved allowlist; reject unknown tokens, NUL/newline content, and malformed requests before launch.
5. Return stable validation codes and safe messages without exposing exception text.
6. Add offline tests using only temporary synthetic files. Confirm the validator contains no process launch or network calls.
7. Keep Patch 014 limited to validation; do not select a runtime, start any process, or launch Android.

### Acceptance criteria
- Missing, malformed, relative, network, traversal, or out-of-root paths fail closed.
- Unsupported argument tokens and malformed token arrays fail before any launch handoff.
- Valid synthetic requests pass the pure validator; no process or network callback can run.
- Tests clean up only their own temporary fixtures; user data and system configuration remain untouched.
- Regression tests and the 200-ID roadmap check pass.

### Baseline
Patch 013 implementation commit 01d4780a5ff5dc72cd944e3709b7461644ff7f50 and its verified parent 1c2ffe8b79f8c3a46d5ce4c3470fb69decba0bec are in main history. Review latest main before editing. No runtime has been selected, no production launch adapter exists, and Android guest POC remains NOT RUN.

### Status
Ready to begin after verifying latest main and re-reading the project instructions.

