# Runtime candidate review — 2026-12-31 04:08 Cairo

## Project state
Reviewed AGENTS.md, README.md, PROGRESS.md and NEXT_PATCH.md on the runtime-provenance work branch. The project records 19/200 patches complete. Patch 018 live guest acceptance remains NOT RUN; Patch 021 concrete provider remains blocked pending an approved guest and backend. The Windows host virtualization evidence is unknown in the managed task environment and must not be generalized to the user's machine.

## New public upstream evidence
EasyDroid v0.2.0-alpha was published 2026-12-27 (tag commit prefix 38a2906). Its release notes report fixes for blank emulator window, mouse event capture, crosvm host-GL concurrency crash, keyboard injection and configurable resolution. They report an 18/18 soak result for the upstream smoke test. Known limitations include QuickStep/recents incompatibility, ARM translation failure for a named app, missing x86_32 ABI, an app verification install failure and a list-based rather than canvas keymap editor.

The upstream README describes crosvm/WHPX on Windows, AOSP 12, a separate WindyAOSP manifest with per-file size and SHA-256, and states libhoudini/libndk are proprietary and not redistributed by EasyDroid. The release installer digest is publisher-provided evidence only; it has not been downloaded or locally recomputed.

## Decision
Keep EasyDroid as a research candidate only. Do not select, download, install, launch or redistribute it. The alpha's upstream soak evidence does not prove compatibility on the target Windows host or satisfy the project's licensing, image provenance, performance and user-authorization gates.

## Resume
1. Fetch the current WindyAOSP manifest from its authoritative source and pin the exact commit/release.
2. Record each guest image filename, size and publisher SHA-256; independently recompute hashes only after separate user-approved acquisition.
3. Resolve licensing for every bundled component, especially proprietary ARM translation layers, before any redistribution.
4. Verify WHPX, firmware virtualization, graphics capability and host baseline on the intended Windows host using read-only probes.
5. Only after approval, run Patch 018 start/readiness/stop/timeout/cleanup; then implement the selected provider against the adapter contract.

No installer or image was downloaded, no terms accepted, no host setting changed, and no Android guest was launched in this run.
