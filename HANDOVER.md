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

Patch 008 implementation commit: 531c8e9616b5f76e3766158cdda029e0ac9aebbe
URL: https://github.com/clawahmed-web/Android-Desktop-Lite/commit/531c8e9616b5f76e3766158cdda029e0ac9aebbe
Verified implementation tree: 50c082a41980fa5cc3acecd187a24e834c930132

## Current patch
Patches 001–012 are complete and verified on main. Patch 012 implementation commit: fe14668b748dec24934f23bf1ddad82f11c4dcbb (parent f7138824e525d1e519d672ace5266128b8d5524c). The offline acquisition review displays manifest provenance and live inventory status but has no transfer provider; current candidates remain blocked. Android guest POC remains NOT RUN.

The managed environment still reports QUERY_FAILED for firmware virtualization and hypervisor presence and ACCESS_DENIED for the Windows Hypervisor Platform query. This describes the managed environment only.

## Runtime status
All four inventory entries remain unapproved for redistribution. QEMU is a backend only and requires a separate Android guest. No runtime or image was downloaded, installed, or launched.

## Next patch
Patch 013 defines separate storage roots and lifecycle rules for the system image, per-instance user data, cache, and backups across installed and portable modes. Keep it at design/test level; do not migrate or delete user data or launch a runtime. See NEXT_PATCH.md.

