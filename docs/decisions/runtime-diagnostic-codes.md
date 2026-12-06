# Runtime startup diagnostic codes (Patch 017)

Patch 017 maps stable failure codes to generic user-facing messages and actionable next steps. It is a pure lookup: no runtime is started and no process, network, filesystem, or guest API is used.

## Request contract

Version 1 accepts exactly `schemaVersion` (integer `1`) and `failureCode` (an uppercase stable code identifier). Raw exception text, paths, credentials, and other context are not accepted. Unknown properties or malformed identifiers return `INVALID_DIAGNOSTIC_INPUT` with a generic message and next step.

## Supported mappings

| Source failure code | Diagnostic code | Message | Next action |
|---|---|---|---|
| `RUNTIME_NOT_SELECTED` | `RUNTIME_NOT_SELECTED` | No approved runtime is selected. | Review the runtime source and license status before choosing a runtime. |
| Invalid runtime, executable, image, or working-directory paths | `INVALID_RUNTIME_CONFIGURATION` | The selected runtime configuration could not be validated. | Review the selected runtime and image folders, then validate again. |
| Out-of-root, non-local, traversal, or reparse-point paths | `UNSAFE_PATH` | A selected path is outside the allowed local location. | Choose a local path inside the approved runtime or image root. |
| `UNSUPPORTED_ARGUMENT`, `INVALID_ARGUMENT_ALLOWLIST` | `UNSUPPORTED_ARGUMENT` | The runtime arguments are not supported by the selected adapter. | Remove unsupported tokens using options documented for the selected adapter. |
| `PERMISSION_DENIED` | `ACCESS_DENIED` | The runtime could not access a required user-selected resource. | Choose a location available to your account and review its permissions. |
| `RESOURCE_UNAVAILABLE` | `RESOURCE_UNAVAILABLE` | The host does not currently meet the selected runtime resource needs. | Close optional apps or choose a less demanding supported profile. |
| `OBSERVATION_TIMEOUT` | `START_TIMEOUT` | Android readiness could not be confirmed before the startup deadline. | Check the selected instance and confirm it has stopped before retrying. |
| `ADAPTER_FAILURE`, `INVALID_ADAPTER_RESPONSE`, `SIMULATED_START_FAILURE` | `START_FAILED` | The runtime adapter did not complete startup. | Review the runtime configuration and retry only after source, license, and validation checks pass. |

Each result includes a stable `code`, generic `message`, and human-readable `nextAction`. Unknown but well-formed codes map to `UNKNOWN_STARTUP_FAILURE` and a generic next action without echoing the unknown identifier. Results contain only the stable diagnostic code, generic message, next action, and known/unknown state. They never contain raw exception text or input paths.

## Limits

No process or runtime is started in this patch. These mappings do not diagnose real runtime behavior because no production adapter or Android guest exists yet. `tests/RuntimeDiagnostics.Tests.ps1` checks known and unknown codes, malformed and sensitive inputs, and the no-process/no-network source boundary.
