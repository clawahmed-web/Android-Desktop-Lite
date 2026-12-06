# Next patch

## Patch 003 — Component license inventory

### Goal
Create a machine-readable inventory for every candidate runtime component and a validator that prevents a candidate from being presented as distributable while license evidence is missing.

### Tasks
1. Define fields for component name, version, source URL, license identifier, license file, redistribution status, and evidence notes.
2. Add entries for the runtime candidates already assessed, marking unknown or proprietary parts explicitly.
3. Validate required metadata and allowed status values.
4. Keep the inventory descriptive; do not assert legal clearance based only on a package label.

### Acceptance criteria
- Valid sample inventory passes schema/validator checks.
- Missing source, license, version, or status fails validation.
- Proprietary or unknown components cannot be shown as approved for redistribution.
- Test output is deterministic and reports the exact component row that needs review.

### Status
Not started. Patch 002 must be verified on GitHub main first.