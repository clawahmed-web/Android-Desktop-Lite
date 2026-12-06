# Runtime lifecycle model (Patch 015)

Patch 015 defines a pure in-memory state machine for a future runtime controller. It does not select, start, or stop an Android runtime or any operating-system process.

## States and transitions

| Current state | Operation | Simulated outcome | Next state | Result |
|---|---|---|---|---|
| `stopped` | `start` | none | `start` | `OK` |
| `start` | `complete-start` | `success` | `running` | `OK` |
| `start` | `complete-start` | `failure` | `failed` | `SIMULATED_START_FAILURE` |
| `running` | `request-stop` | none | `stop-requested` | `OK` |
| `stop-requested` | `complete-stop` | `success` | `stopped` | `OK` |
| `stop-requested` | `complete-stop` | `failure` | `failed` | `SIMULATED_STOP_FAILURE` |
| `failed` | `reset` | none | `stopped` | `OK` |

All other transitions return `INVALID_TRANSITION` and preserve the existing state. Completion operations require an explicit `success` or `failure` outcome; missing or irrelevant outcomes return `INVALID_OUTCOME`. A simulated operation failure still records the resulting `failed` state and returns `success=false`, a failure-specific code, and `simulatedOutcome=failure`. Unknown operations, malformed instance IDs, duplicate IDs, invalid models, and unknown instances have stable codes.

## Simulation boundary
No process is invoked in this patch.

Every model and result is marked `simulationOnly=true`; results also report `processStarted=false` and `processStopped=false`. Each lifecycle model keeps its own in-memory instance map, and instance IDs are case-sensitive. The module contains no process launch, network, filesystem, or guest runtime implementation. No lifecycle state proves that a real runtime exists or that a real start or stop occurred.

`tests/RuntimeLifecycle.Tests.ps1` exercises successful and failed transitions, invalid/repeated requests, explicit recovery, two-instance isolation, and the no-process/no-network source boundary.
