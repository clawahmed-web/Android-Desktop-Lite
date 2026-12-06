# Known bugs and blockers

## Product blockers
- Patch 018 live acceptance is deferred. The start/stop procedure and evidence worksheet are ready. Patch 019 has a tested summary calculator and repeatable measurement method. Patch 020 defers runtime selection pending the required guest, host, provenance, and licensing evidence. Patch 021 has tested confirmation handling and deadlines. A read-only reference inventory now records the Android Emulator revisions and image metadata. Patch 021 still needs the selected runtime provider, its actual observations, and callback waits that respect the operation budget.
- No Android guest runtime is selected, integrated, or launched. Patch 010 supplies only the callback contract and fake simulation adapter; Patch 011 validates metadata; Patch 012 adds offline acquisition review; Patch 013 documents storage; Patch 014 validates launch requests only; Patch 015 adds an in-memory lifecycle model that does not control real processes; Patch 016 validates endpoint selection only and does not contact ADB; Patch 017 provides static diagnostic mappings only, with no production runtime errors to consume. There is no production acquisition provider or process adapter, and all candidates remain blocked by inventory review/redistribution statuses.
- No APK installer, UI shell, Phone Link, controller layer, portable mode, or root mode exists yet.
- Runtime licensing and redistribution require a component-level review before choosing a product image.
- The runtime proof of concept has not been executed. Patch 009 source research did not verify guest boot, graphics, input, app compatibility, persistence, performance, or security.

## Environment limitations observed during Patch 001
- CIM access is blocked in this managed execution environment.
- Querying the Windows Hypervisor Platform feature requires elevation; the task environment cannot elevate.
- GPU adapter details and firmware virtualization status therefore remain unknown.
- Android SDK tools are not installed or discoverable on PATH.
- Direct git clone could not resolve github.com; the connected GitHub API is available for read/write operations.
- Patch 008 reports QUERY_FAILED for firmware virtualization and hypervisor presence and ACCESS_DENIED for the Windows Hypervisor Platform query in this managed environment. The actual firmware/feature state therefore remains unknown here.

These are unverified environment capabilities, not confirmed defects on the user's personal PC.
