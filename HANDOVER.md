# Cross-device handover

## Where the project lives
The source of truth is the public GitHub repository:
https://github.com/clawahmed-web/Android-Desktop-Lite

Use branch main. Start by reading AGENTS.md, PROGRESS.md, NEXT_PATCH.md, and the latest GitHub commit. Do not continue from a stale local copy.

## Current status
Patch 001 has been implemented and local tests pass. The remote publication is pending verification. Do not start Patch 002 until the latest main tree contains the Patch 001 files and PROGRESS.md records the remote commit.

Before Patch 001, main was at:
d39fbf6fd929c536f8fe5bd384b0e79ad86b77e2
Commit URL:
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/d39fbf6fd929c536f8fe5bd384b0e79ad86b77e2

## Patch 001 changed files
AGENTS.md, README.md, PROJECT_SPEC.md, USER_REQUIREMENTS.md, ARCHITECTURE.md, ROADMAP.md, PROGRESS.md, CHANGELOG.md, NEXT_PATCH.md, KNOWN_BUGS.md, TEST_REPORT.md, HANDOVER.md, docs/decisions/runtime-evaluation.md, patches/001.md, src/HostProbe/HostProbe.psm1, tools/Get-HostCapabilities.ps1, tests/HostProbe.Tests.ps1.

## Checks
- pwsh -NoLogo -NoProfile -File tests/HostProbe.Tests.ps1 — PASS.
- pwsh -NoLogo -NoProfile -File tools/Get-HostCapabilities.ps1 — PASS.
- Runtime boot and graphics acceleration were not tested.

## Next patch
Patch 002 prepares a reproducible runtime proof-of-concept test plan. Do not accept SDK terms, change firmware/Windows features, or install/download runtime software on the user's behalf.