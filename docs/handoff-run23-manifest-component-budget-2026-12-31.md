# Run 23 handoff — bounded runtime manifest graph

Date: 2026-12-31

## Changes
- `src/RuntimeManifest/RuntimeManifest.psm1`: reject manifests with more than 128 components before dependency traversal.
- `docs/schemas/runtime-manifest.schema.json`: add matching `maxItems: 128`.
- `tests/RuntimeManifest.Tests.ps1`: add a 129-component rejection regression using synthetic example records only.

The cap bounds the per-component dependency graph traversal and keeps schema/runtime validation aligned. No runtime artifacts are downloaded or launched.

## Commits
- Module: `e6746039d3046c020e20e975147eb5c2f6c94705`
- Schema: `f17aaa22c7e5537f6db797d7d4b4a98ed18f1154`
- Test: `f70806c8eb3e6f741216a2a3afb6545af0445995`

## Verification
PowerShell 5.1 and 7 tests have not been run in this execution. Exact-head CI is not yet confirmed. No Android guest, emulator, installer, network transfer, or host setting was touched.

## Resume
Run `tests/RuntimeManifest.Tests.ps1` and the complete PowerShell test suite on exact final SHA. Verify the valid two-component sample remains accepted and 129 entries fail. Runtime selection remains deferred; guest start/stop acceptance remains NOT RUN.
