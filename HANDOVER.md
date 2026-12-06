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
Patch 004 implementation:
4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/4799dd1b31974f2e35ab70d1db1dd9a0d73f2151
Verification record and latest main before Patch 005:
085f4587b2fecb31360761cba9cd35a84b018958
https://github.com/clawahmed-web/Android-Desktop-Lite/commit/085f4587b2fecb31360761cba9cd35a84b018958


Patch 005 implementation commit: 92142d2b31eccbd7439f4987b6998e39608fea39
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/92142d2b31eccbd7439f4987b6998e39608fea39
Latest main before Patch 006: aa2f2a6f9fa043d9f061d0fc28f65ab882d9f53a

Patch 006 implementation commit: 106eb06e7f8b9477679a1fe444d68322c3034599
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/106eb06e7f8b9477679a1fe444d68322c3034599

Patch 007 implementation commit: d2594f2a8522f1115158d0bf38beabd87930f816
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/d2594f2a8522f1115158d0bf38beabd87930f816
Verified implementation tree: 83e60a53e29f412e22976e3cf4adb8074baf230e

## Current patch
Patch 007 implementation is pushed to main and verified. Its tests and live managed-host result are in TEST_REPORT.md. Continue with Patch 008 from the newest main head.

The Patch 007 check on this managed host returned UNKNOWN overall: Windows 10+, x64, recognized Intel Core generation, and 16.87 GB physical memory passed; firmware virtualization and free space on the Windows system volume were unavailable. This is not evidence about the user's PC.

## Runtime status
No Android guest is selected, downloaded, or launched. Hypervisor and GPU state are unknown in this environment. Do not accept SDK terms, enable Windows features, or install runtime software on the user's behalf.

## Next patch
Patch 008 improves virtualization and WHPX state reporting. Start by reading AGENTS.md, PROGRESS.md, NEXT_PATCH.md, and the latest main commit.
