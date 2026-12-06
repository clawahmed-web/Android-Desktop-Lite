# Runtime selection decision

**Decision:** DEFERRED  
**Production adapter:** BLOCKED (Patch 021)  
**Selected guest and backend:** None  
**Live guest evidence:** NOT RUN (Patch 018)  
**Target-host performance:** NOT RUN. Patch 019 supplies the measurement method.

The candidate comparison and license inventory do not establish an exact, approved Android guest and Windows backend pair. The intended host's virtualization and graphics support still need observation. The user deferred the live test while independent work continued. There is no evidence yet to select a runtime for integration.

## Recorded candidate blockers

| Inventory ID | Status | Blocking evidence |
|---|---|---|
| `google-android-emulator-reference` | DEFERRED | Reference route only. Exact emulator build and Android system image are unpinned, and permitted use and distribution of the selected packages are unresolved. |
| `bliss-os-foss-vanilla` | DEFERRED | The comparison records uncertainty about a current, supported public guest. Component rights and a verified Windows backend and renderer are unresolved. |
| `android-x86-8-1-r6` | DEFERRED | The available stable image in the inventory is a legacy release. The reviewed evidence does not establish supported security maintenance for that image, or its complete component and host compatibility record. |
| `qemu-system-backend` | DEFERRED | The backend supplies no Android guest. It needs a separately sourced image, a pinned backend build, and review of the pair's license, maintenance, and Windows compatibility. |

See the [component inventory](../../runtime-components.json) and [candidate comparison](runtime-comparison.md) for source references and recorded limitations. Each inventory row is still unreviewed and not evaluated for redistribution.

## Evidence required to reopen

1. Identify one exact Android image and Windows backend build. Record official sources, verified artifact provenance, ABI/API, the image's update and security maintenance path, and every required component's terms. Record the intended distribution model and its review. User-installed and bundled distributions each need review for their intended use.
2. Get the user's approval for a disposable local test instance and confirm they handle applicable terms personally. Verify the accelerator and prerequisites on the intended Windows host. Apply the existing [acquisition review](runtime-acquisition.md) to any proposed artifact transfer.
3. Run [Patch 018's live start and stop procedure](../../tests/runtime-poc/START_STOP.md) and record its acceptance. Complete the [runtime proof of concept](../../tests/runtime-poc/README.md) for rendering, input, bridge, networking, persistence, and representative app ABI/API compatibility as applicable.
4. Capture the [Patch 019 baseline](runtime-performance-baseline.md) on the same approved configuration. Record unavailable measurements with reasons. Evaluate the evidence before choosing the runtime. Document the selected versions or keep the decision deferred with updated blockers.

For an existing Windows Android Emulator setup, the [read-only reference check](android-emulator-reference-check.md) can collect exact installed package metadata for the first step. This is reference evidence for the candidate review.

## Integration after selection

Start Patch 021 with a concrete provider for the approved runtime, behind the existing [adapter contract](runtime-adapter-contract.md). Enumeration should report only explicitly configured runtime and guest candidates. Capabilities should preserve unknown states. Start should report observed readiness for the selected guest and stop should report observed exit for the same instance. The provider needs contract checks and the target-host lifecycle evidence. An adapter with simulation results is suitable for exercising the contract while the runtime decision is deferred.
