# Next patch

## Patch 009 — runtime candidate comparison

### Goal
Compare the recorded runtime and virtualization candidates using current primary-source evidence, while keeping licensing and redistribution decisions explicit.

### Tasks
1. Re-read AGENTS.md, PROGRESS.md, runtime-components.json, and docs/decisions/runtime-evaluation.md from latest main.
2. Verify current official sources for Android Emulator, Bliss OS, Android-x86, and QEMU.
3. Compare Windows x64 support, maturity/maintenance, acceleration/graphics, Android guest availability, security posture, and license/distribution constraints.
4. Cite each material finding with its primary source and review date; mark unverified points UNKNOWN.
5. Keep the Android guest proof of concept and product redistribution decision separate from document research.

### Acceptance criteria
- Each candidate has comparable evidence across all requested dimensions or an explicit UNKNOWN.
- Backend-only components are clearly distinguished from complete Android guest images.
- No candidate is marked selected, licensed for redistribution, or runtime-tested without the required evidence.
- Patch 001–008 regression checks pass.

### Current baseline evidence
Patch 008 is verified on main at implementation commit 531c8e9616b5f76e3766158cdda029e0ac9aebbe. The Android guest proof of concept remains NOT RUN. The existing runtime inventory has four unapproved candidates; no current runtime source has been downloaded or installed.

### Status
Ready to begin from the newest main commit. Verify current upstream facts because release, maintenance, compatibility, and licensing information can change.
