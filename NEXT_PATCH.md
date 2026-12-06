# Next patch

## Patch 018 — non-destructive runtime launch/stop spike

### Goal
Prove that an approved Android test guest can start and stop without altering Windows boot settings or damaging existing host configuration.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Verify that a specific guest/runtime is approved for local testing and that its official terms and source are clear. Do not accept terms or download/install artifacts without explicit user approval.
3. Check host prerequisites and define a reversible test plan, including process ownership, timeout, cleanup, and confirmation that no boot settings are changed.
4. Implement only the minimum isolated launcher needed for the approved test guest; preserve argument-array handling and revalidate paths immediately before launch.
5. Run start, readiness, stop, timeout, and cleanup checks on the approved guest; capture non-sensitive results.
6. If no approved guest or safe host prerequisite is available, record the POC as NOT RUN and do not mark the acceptance complete.

### Acceptance criteria
- The approved test guest starts and stops successfully in the intended desktop context.
- The test does not change Windows boot configuration or leave the guest running after completion.
- Launch paths and arguments are revalidated; timeout and cleanup behavior are demonstrated.
- Tests and logs omit secrets, raw personal paths, and proprietary guest images.

### Baseline
Patch 017 implementation commit a397c0f7b13f7da1754d228671b813c2ae739e1c and parent 79baf3102131c9fb32f5fe2bd29d3f3df1895d51 are in main history. No production runtime or Android guest is currently selected; existing candidates have unresolved license/redistribution review and host virtualization is unknown. Android guest POC remains NOT RUN.

### Status
Preflight review required. Do not launch until the runtime and test authorization gates are satisfied.
