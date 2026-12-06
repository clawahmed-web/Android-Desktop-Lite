# Runtime adapter contract

**Status:** Patch 010 added the contract and its simulation tests. Patch 021 preparation adds an observation requirement and time limits for Runtime-mode transitions. The production provider and Windows guest test remain pending.

## Adapter descriptor

An adapter is created with a stable lowercase hyphenated adapter ID, a mode of Simulation or Runtime, and four callbacks: Enumerate, GetCapabilities, Start, and Stop. Each callback is a PowerShell script block.

The current fake uses Simulation mode. Its results always include isSimulation=true. Setting a descriptor to Runtime does not itself install, select, or launch any runtime; the callback provider would have to implement those operations in a later patch.

## Candidate records

Enumerate returns zero or more records with:

- id: stable lowercase hyphenated identifier, unique within the adapter.
- name: non-empty display name.
- kind: guest or backend.

A backend may report capabilities, but this contract refuses to start or stop it as an Android guest. A backend such as QEMU does not supply an Android guest by itself.

## Capabilities

GetCapabilities accepts one enumerated record and returns a non-empty map. Every capability value is exactly supported, unsupported, or unknown. Unknown is a valid result and must not be converted to supported.

## Operation result

Every public operation returns the same fields:

| Field | Meaning |
|---|---|
| schemaVersion | Contract version, currently 1. |
| operation | enumerate, capabilities, start, or stop. |
| adapterId | Adapter that returned the result, or unknown when the descriptor is invalid. |
| isSimulation | True for fake/simulation results; these are never proof of a real launch. |
| success | Whether the requested contract operation succeeded. |
| code | Stable result code. |
| state | available, reported, running, stopped, failed, or unknown. |
| candidateId | Candidate used by a candidate-specific operation, otherwise null. |
| candidates | Validated records for enumeration, otherwise an empty array. |
| capabilities | Validated capability map, otherwise an empty map. |

Success codes are OK. Stable failure codes are INVALID_ADAPTER, INVALID_INPUT, UNKNOWN_CANDIDATE, INVALID_ADAPTER_RESPONSE, ADAPTER_FAILURE, INVALID_TRANSITION, and UNSUPPORTED_TARGET_KIND. Adapter exceptions are converted to ADAPTER_FAILURE without copying exception text into the result.

Start succeeds only with state running; stop succeeds only with state stopped. Repeated or invalid transitions return a failure code. No process, download, Windows feature, SDK, image, or real Android guest is involved in this patch.

## Runtime-mode transition observations (Patch 021 preparation)

Runtime mode requires the provider to register an `ObserveGuestState` callback before either transition is allowed. Enumeration and capability queries remain available. Simulation mode is unchanged.

1. The start or stop callback performs the operation for the selected guest. With its successful result, it returns `instanceId`, a nonempty GUID naming the launch session in the provider's private ownership records. Allocate a new ID per launch. Stop uses the same instance ID as the session it stopped. The provider verifies ownership **before** acting.
2. The adapter invokes `ObserveGuestState` with the selected candidate, operation (`start` or `stop`), instance ID, and remaining milliseconds. The observer returns one record with the observed `candidateId`, the same GUID in `instanceId`, and a `state` of `ready`, `exited`, `pending`, or `unknown`.
3. Return `ready` only when the provider's documented Android readiness probe has confirmed this specific live session. Return `exited` only after observing the owned process and helpers exit. Use `pending` only when another observation may succeed within the budget. Use `unknown` when the provider cannot verify the state. The provider retains ownership for cleanup if observation fails or is unavailable. A GUID ties the report to a session; it does not establish the underlying process or guest state.

Start success requires `ready` and stop success requires `exited`. Missing observer returns `INVALID_ADAPTER` before dispatch. Missing or mismatched identity, malformed observations, or multiple results return `INVALID_ADAPTER_RESPONSE`. Unknown or unexpected state and observer errors return `ADAPTER_FAILURE`. An expired operation returns `OBSERVATION_TIMEOUT`. A failed confirmation leaves the public state `unknown`. The result still uses schema version 1 and omits private instance IDs and observer error details.

The test runs synthetic callbacks through both Runtime-mode entry points. The live test requires the selected runtime's actual readiness and exit observers.

### Transition deadlines

The Runtime-mode deadline starts before the start or stop callback and uses a monotonic clock. The constructor sets a default of 180,000 milliseconds for startup and 30,000 for shutdown. The `StartTimeoutMilliseconds` and `StopTimeoutMilliseconds` options accept whole milliseconds from 1 to 600,000. The initial time budget is the optional second positional argument to the Runtime-mode start or stop callback.

The observer receives the remaining time on each probe. A matching `pending` result is rechecked after up to 100 milliseconds, capped by the remaining budget. A result that arrives at or after the deadline cannot confirm success. A timeout reports the state as unknown and skips further probes. The [startup diagnostic](runtime-diagnostic-codes.md) advises checking the selected instance before retrying.

Callbacks are synchronous. Each provider must honor the supplied time budget for its own waits and child commands. The deadline prevents another probe or a late success, but cannot interrupt a blocked callback. The provider retains ownership on timeout for controlled cleanup. Simulation callbacks keep their existing signature.
