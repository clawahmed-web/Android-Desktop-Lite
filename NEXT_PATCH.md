# Next patch

## Patch 004 — Artifact SHA-256 verifier

### Goal
Add a local-only tool to verify a user-selected runtime artifact against a trusted expected SHA-256 digest before it can be used in a proof of concept.

### Tasks
1. Require a file path and expected 64-character hexadecimal digest.
2. Compute SHA-256 without modifying or uploading the artifact.
3. Compare digests case-insensitively and use a fixed-time comparison where supported.
4. Return distinct results for match, mismatch, missing file, and invalid digest.
5. Add tests using temporary text fixtures; never add a runtime image to the repository.

### Acceptance criteria
- Correct digest passes.
- Mismatched digest fails with a clear message.
- Missing file and malformed digest fail safely.
- No network access or system changes occur.

### Status
Not started. Patch 003 must be verified on GitHub main first.