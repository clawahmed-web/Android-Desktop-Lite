# Next patch

## Patch 011 — runtime manifest format

### Goal
Define and validate a strict, versioned manifest for runtime components so a later implementation can pin source, version, architecture, digest, and license references before considering acquisition.

### Tasks
1. Re-read AGENTS.md, PROGRESS.md, ROADMAP.md, runtime-components.json, and runtime decision documents from latest main.
2. Design a versioned manifest schema for a backend and an Android guest as distinct component types.
3. Require a stable ID, name, source URL, exact version, architecture, SHA-256 digest, and license ID/reference; reject empty, malformed, or inconsistent records.
4. Keep approval separate from evidence. No manifest should imply a license or redistribution approval that is absent from the license inventory.
5. Add tests for valid guest/backend records, bad hashes, missing fields, duplicate IDs, invalid URLs, wrong types, and approval inconsistencies.
6. Do not select, download, install, or launch a runtime. Update docs and cross-device continuation instructions.

### Acceptance criteria
- A versioned JSON Schema and example manifest define all required fields.
- Guest images and virtualization backends cannot be confused.
- The validator rejects malformed records, non-HTTPS sources/license links, invalid SHA-256 values, and unsupported schema versions.
- The example remains clearly synthetic or unselected and grants no redistribution rights.
- Patch 001–010 regression tests, inventory validation, and 200-item roadmap check pass.

### Baseline
Patch 010 implementation commit 9c11909f8a2a27c048a414e36b5448c65033a651 is in main history. Read the latest main head before editing. No production runtime adapter exists, runtime selection remains open, and Android guest POC remains NOT RUN.

### Status
Ready to begin. The manifest is metadata and validation only; it does not authorize or start an Android runtime.