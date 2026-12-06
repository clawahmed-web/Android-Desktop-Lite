# Changelog

## Patch 003 — Runtime component license inventory
- Added a JSON schema and inventory for Android Emulator, Bliss OS, Android-x86, and QEMU.
- Added a validator that requires source and license references and blocks approval while license review or proprietary-component inventory is incomplete.
- Added tests for missing fields, duplicate IDs, non-HTTPS provenance, and unsafe approval.
- No runtime candidate is approved for redistribution.

## Patch 002 — Runtime proof-of-concept plan
- Added a repeatable manual test plan and result template for guest boot, acceleration, ADB, input, display, network, and persistence.
- Added a documentation validation test.
- No runtime was installed or tested; SDK terms remain for the user to accept directly if they choose that path.
- Commit 2a37d0f48b6a06f75b7ac3b55c8b3952c0ca9f3c is verified on main.

## Patch 001 — Foundation and runtime evaluation
- Added a read-only Windows capability report with explicit unknown values.
- Added tests for JSON shape, field mapping, and unavailable values.
- Added project requirements, architecture, runtime evaluation, handover docs, and a numbered 200-patch plan.
- Commit 144dc0255d5473fb773f405822254849e2aeaece is verified on main.