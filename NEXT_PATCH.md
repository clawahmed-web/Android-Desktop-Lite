# Next patch

## Patch 005 — Versioned capability report schema

### Goal
Define a versioned schema for host and runtime capability reports and validate real and fixture reports against it.

### Tasks
1. Specify required host, CPU, memory, virtualization, graphics, tooling, and limitation fields.
2. Define how unknown values are represented without false failure.
3. Add a schema-validation check that does not contact a network service.
4. Update the host probe tests and report docs to match the schema.

### Acceptance criteria
- Valid complete and partial reports pass.
- Missing required fields, wrong types, and unsupported schema versions fail.
- Unknown capabilities remain null with a corresponding limitation.
- No host configuration is changed.

### Status
Not started. Patch 004 must be verified on GitHub main first.