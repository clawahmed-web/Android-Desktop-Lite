# Next patch

## Patch 013 — guest storage layout design

### Goal
Define separate storage locations and lifecycle rules for the Android system image, user data, cache, and backups across installed and portable modes.

### Tasks
1. Read AGENTS.md, PROGRESS.md, ROADMAP.md, ARCHITECTURE.md, PROJECT_SPEC.md, and the latest GitHub main commit.
2. Define logical storage roots for the immutable/runtime system image, per-instance user data, regenerable cache, and user-selected backups.
3. Specify which data is shared or isolated across multiple instances and how installed, portable, and full portable modes map to storage without assuming a drive letter.
4. Document path validation, low-space behavior, permissions, backup/restore boundaries, and safe handling of removable drives.
5. Add offline documentation checks for the separation and mode mapping.
6. Keep Patch 013 at design level; do not migrate, delete, or rewrite user data and do not launch a runtime.

### Acceptance criteria
- System image, user data, cache, and backups have separate documented roots and ownership rules.
- Installed, portable, and full portable modes are described without conflating temporary cache with persistent data.
- Removable-drive loss, low space, and backup/restore behavior have explicit safe outcomes.
- Tests and the 200-ID roadmap check pass; no user files are changed.

### Baseline
Patch 012 implementation commit fe14668b748dec24934f23bf1ddad82f11c4dcbb and its verified parent f7138824e525d1e519d672ace5266128b8d5524c are in main history. Review the latest main before editing. No runtime acquisition provider exists; all inventory candidates remain blocked; Android guest POC remains NOT RUN.

### Status
Ready to begin after verifying the latest main and re-reading the project instructions.

