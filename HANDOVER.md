# Cross-device handover

## Where the project lives
The source of truth is the public GitHub repository:
https://github.com/clawahmed-web/Android-Desktop-Lite

Use branch main. Start by reading AGENTS.md, PROGRESS.md, NEXT_PATCH.md, and the latest GitHub commit. Do not continue from a stale local copy.

## Verified patches
Patch 001:
144dc0255d5473fb773f405822254849e2aeaece
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/144dc0255d5473fb773f405822254849e2aeaece

Patch 002:
2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c

## Current patch
Patch 003 adds the component license schema, candidate inventory, validator, and tests. Local tests pass. Do not count it complete until its commit is on main and the remote tree is verified.

## Runtime status
No Android guest is selected, downloaded, or launched. Hypervisor and GPU state are unknown in this environment. Do not accept SDK terms, enable Windows features, or install runtime software on the user's behalf.

## Next patch
Patch 004 adds a local-only SHA-256 artifact verifier. Never commit runtime images, user APKs, credentials, or phone-pairing secrets.