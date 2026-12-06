# Architecture

## Status

This is a target architecture for incremental work. Patches 001–009 implement read-only host capability reports, validation, privacy-safe export, a reference baseline checker, and runtime candidate evidence. Patch 009 selected no backend or Android guest. Patch 010 adds the runtime adapter contract and fake tests; Patch 011 adds artifact manifest validation; Patch 012 adds an offline acquisition review and confirmation gate; Patch 013 documents storage roots; Patch 014 validates launch request paths and argument tokens without starting a process. Patch 015 adds a simulation-only in-memory lifecycle model; it does not implement process control. Patch 016 validates explicitly selected loopback ADB endpoints only and performs no query. Patch 017 maps known startup failures to safe, stable diagnostic codes without runtime access. No production runtime adapter, acquisition provider, path manager, installer, UI, Phone Link, or controller layer exists yet. See the relevant decision records under docs/decisions.

## Proposed layers

1. Windows desktop shell
   - Window lifecycle, settings, localization, dialogs, update status, and user-facing diagnostics.
2. Runtime adapter
   - A narrow interface for discovering, configuring, starting, stopping, and reporting a guest runtime.
   - Runtime-specific paths, arguments, versions, and capabilities stay behind this interface.
3. Guest lifecycle and storage
   - Per-instance configuration, snapshots/backups, disk placement, installed/portable modes, and safe shutdown.
4. Android bridge
   - ADB or a documented guest protocol for install, launch, clipboard, file transfer, and diagnostics.
   - Any exposed bridge must be authenticated, restricted to loopback/LAN as designed, and explicitly authorized.
5. App and input services
   - Package validation and installation; keyboard, mouse, controller, and permitted touch mappings.
6. Optional phone integration
   - Paired-device identity, consent scopes, encrypted transport, revocation, and opt-in remote access.
7. Diagnostics and update service
   - Read-only host capability report, baseline assessment, runtime inventory, update provenance, logs with user-controlled export, and migration checks.

## Runtime decision gate

Do not hard-code a runtime into the product until a proof of concept establishes:
- current Windows x64 installation and launch steps;
- supported virtualization and graphics paths;
- real boot, input, network, ADB, and data persistence results;
- app ABI/API compatibility observations;
- exact license and redistribution limits for every bundled component;
- a maintenance and security-update path.

Current evidence and open questions are tracked in docs/decisions/runtime-evaluation.md. [Patch 020's selection decision](docs/decisions/runtime-selection.md) defers production integration until one candidate clears the evidence requirements.

## Security boundaries

- No unauthenticated host-control endpoint.
- Guest sharing is explicit and scoped; no implicit access to user folders.
- QR pairing establishes authenticated identity; revoke must terminate future sessions.
- Clipboard, notifications, audio, sensors, and remote access are off until opted into.
- Never place credentials, pairing secrets, APKs, Google images, or proprietary runtime images in the repository.
- Root remains manual, per-instance, off by default, and never used to defeat app checks.

## Patch 001 implementation

The host probe gathers OS/build/architecture, CPU, physical memory, virtualization and WHPX status when readable, graphics adapters when readable, and Android SDK tool paths. It is read-only and emits JSON. Failed or privileged queries remain null and are listed as limitations.

## Patch 007 implementation

The baseline checker validates a version 1 host report and returns one PASS, FAIL, or UNKNOWN row for OS version, x64 architecture, CPU, firmware virtualization, physical memory, and system-volume free space. Its numeric and CPU comparison values are explicitly scoped to the Android Studio/Emulator upstream reference, not to an approved product-wide requirement. It never configures virtualization or contacts a network service. The disk result covers only the Windows system volume and may not represent a future user-selected runtime location.

## Patch 008 implementation

The host probe preserves confirmed boolean values for firmware virtualization and hypervisor presence, and known Windows feature states. When a value is unavailable, its field-specific limitation uses ACCESS_DENIED, QUERY_FAILED, NO_RESULT, or UNSUPPORTED. Exception messages are not copied into host reports. Safe diagnostic reports continue to omit limitation details.

## Patch 009 decision record

The candidate comparison keeps the runtime behind an adapter and distinguishes QEMU backend capability from a separately sourced Android guest. No candidate is selected, installed, or approved for redistribution. See docs/decisions/runtime-comparison.md.

## Patch 010 implementation

The RuntimeAdapter module normalizes enumerate, capability, start, and stop operations behind callbacks. Results include schemaVersion 1, a stable result code and state, and isSimulation. Guest and backend candidates remain distinct; backend candidates cannot start or stop as Android guests. The only adapter exercised is a fake simulation. No process or Android image is launched.

## Patch 011 manifest boundary

A manifest records pinned guest and backend artifacts separately and references license terms without duplicating approval state. License review remains in runtime-components.json. Validation checks schema and internal references only; it does not verify external provenance, a downloaded file, license rights, or runtime compatibility.

## Patch 012 acquisition boundary

The offline acquisition review requires an explicit guest ID, resolves backend dependencies, and displays pinned artifact metadata alongside current license inventory statuses. A separate explicit confirmation is required, but no production transfer provider exists. Any future provider must use a separately trusted expected digest and record provenance; the in-memory review and simulated callback are not an acquisition receipt. See docs/decisions/runtime-acquisition.md.

## Patch 013 storage boundary

The storage design separates shared immutable runtime images, persistent per-instance user data, regenerable per-instance cache, and user-owned backups. Installed, portable program, and full portable modes map to these logical roots without fixed drive letters. The design defines low-space, removable-drive loss, permission, and restore rules, but does not implement a path manager or change user data. See docs/decisions/storage-layout.md.

## Patch 014 launch boundary

RuntimeArguments validates a versioned request, local canonical path containment, reparse-point boundaries, and exact adapter-approved argument tokens. It returns normalized request data but does not invoke a process or network API. It does not verify signatures, publisher identity, licensing, image digest, or later path availability. See docs/decisions/runtime-launch-validation.md.

## Patch 015 lifecycle boundary

The in-memory lifecycle model exposes the states `stopped`, `start`, `running`, `stop-requested`, and `failed`. Simulated failure outcomes move state to `failed`; only explicit reset returns it to `stopped`. Every result is marked simulation-only. No process handle, persistence, network, or guest implementation exists.

## Patch 016 ADB endpoint boundary

The policy accepts only an explicit user selection containing a numeric IPv4 or bracketed IPv6 loopback endpoint and valid port. It rejects hostnames and remote or wildcard addresses without resolving them. The validated endpoint is not contacted in this patch; no ADB process or network discovery exists.

## Patch 017 diagnostic boundary

Startup diagnostics are a pure mapping from stable failure codes to generic messages and next actions. Unknown codes do not reveal their input. No production runtime exists to generate real startup errors yet.

## Patch 019 measurement boundary

The [runtime performance protocol](docs/decisions/runtime-performance-baseline.md) defines comparable cold and warm boot, idle CPU and working set, and frame timing. The offline summary calculator accepts sanitized numeric samples. Measurements originate from the approved runtime on the intended Windows test host.

## Patch 021 preparation

The shared Runtime-mode adapter validates a separate readiness or exit observation for the chosen guest and launch session. Separate monotonic deadlines cover dispatch and observation. Providers must bound their synchronous callbacks and retain ownership if observation times out. Providers will supply the actual Windows process ownership and Android readiness probes behind this boundary. The separate [Android Emulator reference check](docs/decisions/android-emulator-reference-check.md) reports the installed package revisions for one explicitly selected SDK and AVD. See the [adapter contract](docs/decisions/runtime-adapter-contract.md).
