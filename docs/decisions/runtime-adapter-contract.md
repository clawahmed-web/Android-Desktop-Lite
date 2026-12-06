# Runtime adapter contract

**Status:** Patch 010 implements the contract and exercises it with a simulation-only fake. There is no production runtime adapter and no Android guest POC.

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
