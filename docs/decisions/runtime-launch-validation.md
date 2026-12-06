# Runtime launch request validation (Patch 014)

Patch 014 adds a pure validator for the data a future runtime adapter would need before it can form a launch request. It does not select an adapter or start a process.

## Request contract

Version 1 requests contain exactly these fields:

- `schemaVersion`: integer `1`.
- `runtimeRoot`: existing local directory selected for the runtime.
- `executablePath`: existing `.exe` file inside `runtimeRoot`.
- `workingDirectory`: existing directory at or below `runtimeRoot`.
- `guestImageRoot`: separately selected existing local directory for the guest image.
- `guestImagePath`: existing file below `guestImageRoot`.
- `arguments`: an array of separate string tokens. A single preformatted command-line string is rejected.

The caller also supplies the selected adapter's approved argument-token allowlist. Every request token must match one of those tokens exactly. The validator does not decide which runtime flags are appropriate; no runtime candidate or adapter is selected yet. Future process code must preserve the token array and pass it to an argument-safe process API, never concatenate it into a shell command.

## Path checks

Paths must be fully qualified local Windows paths. The validator rejects missing files/directories, relative paths, UNC/network and device-namespace paths, wildcard/control characters, traversal segments, non-EXE runtime files, and paths outside their selected roots. Canonical containment comparisons are case-insensitive. Reparse points within the runtime or image roots are rejected to prevent a child link from escaping the selected root. Unknown request fields and unsupported schema versions fail closed.

Successful validation returns normalized paths and the exact token array with code `OK`. Stable error codes identify malformed requests, non-local/traversal paths, missing or invalid roots, out-of-root executable/working-directory/image paths, malformed or unsupported arguments, reparse points, and path-check failures. Error messages are generic and do not include raw exception details.

## Limits

This check proves only that the request is structurally valid and its paths resolve inside the supplied roots at validation time. It does not verify executable signatures, publisher identity, runtime licensing, image hashes, permissions for a later process, free disk space, or adapter support. A path could also change after validation; a future launch adapter must revalidate immediately before use. No path is launched by this patch, and there is no fallback to a shell or another runtime.

`tests/RuntimeArguments.Tests.ps1` creates synthetic files under a unique temporary directory, exercises valid and rejected requests, checks source for process/network APIs, confirms the files remain unchanged, and removes only the fixtures it created.

