# Next patch

## Patch 007 — Windows host baseline checker

### Goal
Report whether the host meets the project's documented minimum OS, architecture, CPU, memory, and storage prerequisites without changing Windows settings.

### Tasks
1. Define explicit minimum requirements from the approved project specification.
2. Compare the versioned capability report against those requirements.
3. Report PASS, FAIL, or UNKNOWN for each requirement and an overall result.
4. Add complete, failing, and unknown fixtures.

### Acceptance criteria
- OS architecture and minimum requirements produce pass, fail, or unknown.
- Unknown inputs never become a false pass or false fail.
- No host configuration changes or network access occur.

### Status
Ready. Patch 006 is verified on main; begin by checking the latest main head and the Patch 007 acceptance criteria.