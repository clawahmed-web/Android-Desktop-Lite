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

Patch 003:
800edaabbb5d737605cda2c788f001c7d2feeb5e
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/800edaabbb5d737605cda2c788f001c7d2feeb5e

## Current patch
Patch 004 is complete and remotely verified on main. Commit: 4799dd1b31974f2e35ab70d1db1dd9a0d73f2151. Local checks and exact changed files are in PROGRESS.md.

## Runtime status
No Android guest is selected, downloaded, or launched. Hypervisor and GPU state are unknown in this environment. Do not accept SDK terms, enable Windows features, or install runtime software on the user's behalf.

## Next patch
Patch 005 adds versioned validation for host/runtime capability reports. Never commit runtime images, user APKs, credentials, or phone-pairing secrets.