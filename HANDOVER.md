# Cross-device handover

## Where the project lives
The source of truth is the public GitHub repository:
https://github.com/clawahmed-web/Android-Desktop-Lite

Use branch main. Start by reading AGENTS.md, PROGRESS.md, NEXT_PATCH.md, and the latest GitHub commit. Do not continue from a stale local copy.

## Verified patch
Patch 001 is verified on main:
144dc0255d5473fb773f405822254849e2aeaece
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/144dc0255d5473fb773f405822254849e2aeaece

It added the host capability probe, tests, runtime feasibility review, requirements, architecture, roadmap, and handover docs.

## Current patch
Patch 002 adds the reproducible runtime POC plan and its documentation check. Local plan tests pass. Do not count the patch complete until its commit is visible on main and its file tree is verified.

## Patch 001 checks
- pwsh -NoLogo -NoProfile -File tests/HostProbe.Tests.ps1 — PASS.
- pwsh -NoLogo -NoProfile -File tools/Get-HostCapabilities.ps1 — PASS.
- Runtime boot and graphics acceleration were not tested.

## Next patch
Patch 003 adds a component license inventory and validator. No runtime or proprietary image may be bundled before its license review is complete.