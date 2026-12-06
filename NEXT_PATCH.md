# Next patch

## Patch 012 — opt-in runtime artifact acquisition design

### Goal
Design a safe, user-controlled flow for acquiring a specifically selected runtime artifact from a pinned manifest without starting any download before the user explicitly selects it.

### Tasks
1. Re-read AGENTS.md, PROGRESS.md, ROADMAP.md, the runtime manifest schema/example, and license inventory from latest main.
2. Define the selection state and user confirmation boundary. No default candidate, implicit selection, background transfer, installation, or SDK terms acceptance.
3. Before confirmation, display component type (guest/backend), exact name/version/architecture, source and download URLs, expected SHA-256, license identifier/reference, and current inventory review/redistribution statuses.
4. Define how provenance is kept with the acquired artifact and how its SHA-256 is checked against a separately trusted expected digest.
5. Add offline tests proving no transfer callback runs before explicit selection/confirmation, and failure/decline paths do not alter files.
6. Keep Patch 012 at design/test level; do not download, install, or launch any runtime or guest.

### Acceptance criteria
- Selection, provenance display, confirmation, decline, and failure states are explicit.
- No network call is possible in the test implementation before confirmation.
- Guest and backend artifacts remain distinct and linked through manifest component IDs.
- License status comes from runtime-components.json; a manifest alone never authorizes distribution.
- Patch 001–011 regressions, manifest tests, license inventory checks, and roadmap count pass.

### Baseline
Patch 011 implementation commit 788d0ca60dba2d264f86f2f9aab2148c3386ee79 is in main history. Read the latest main before editing. No production runtime adapter or acquisition flow exists, no candidate is selected, and Android guest POC remains NOT RUN.

### Status
Ready to begin. This patch must not start a transfer or install an artifact.