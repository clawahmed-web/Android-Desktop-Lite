# Guest storage layout (Patch 013)

This is a design contract for future implementation, not an implemented path manager. The four storage classes have separate logical roots. They may share a volume, but one class must never be substituted for another or placed in the same leaf directory.

## Data classes and ownership

| Class | Logical root | Contents | Lifetime and sharing |
|---|---|---|---|
| System image | `RuntimeRoot/runtimes/{runtime-id}/{version}` | Verified immutable Android guest base image and its manifest reference | Shared read-only across instances using the same runtime version. Updates create a new version directory; they do not rewrite a version in use. |
| User data | `InstanceRoot/{instance-id}/data` | Per-instance Android userdata, installed app/game state, settings, and any writable system overlay | Persistent and isolated per instance. No other instance shares writable files. |
| Cache | `InstanceRoot/{instance-id}/cache` | Re-creatable shader, download-staging, and temporary files | Disposable and isolated per instance. Never the only copy of user state; excluded from backups. |
| Backups | `BackupRoot/{instance-id}/{backup-id}` | User-requested snapshots of persistent instance data plus a small metadata record | User-owned, versioned copies. Separate from the live data and cache roots. Retention or deletion requires a future explicit user policy. |

`RuntimeRoot`, `InstanceRoot`, `CacheRoot`, and `BackupRoot` are resolved logical roots, not fixed drive letters. Each instance has a stable opaque ID. Android app data, installed packages, and game saves belong to that instance's persistent user-data root. The base system image is never writable by a guest; any required per-instance system overlay belongs under that instance's data root.

## Mode mapping

| Mode | Program files | Runtime system image | User data and cache | Backups |
|---|---|---|---|---|
| Installed | User-selected install location | Per-user runtime store, by default under `%LOCALAPPDATA%\AndroidDesktopLite\runtimes` | Per-user instance roots under `%LOCALAPPDATA%\AndroidDesktopLite\instances\{instance-id}\data` and `...\cache` | Separate backup root. The default may be a dedicated `backups` directory under the per-user application state root; the user can choose another location. |
| Portable program | Selected removable drive contains the host program only | Runtime store under a user-selected persistent folder on the host PC | User-selected host-PC state root, with separate `instances\{instance-id}\data` and `...\cache` directories | User-selected backup destination, distinct from live data. It may be on the PC disk; a different physical device is needed for protection from that disk's failure. |
| Full portable | Selected removable drive contains the host program and all selected state | `PortableRoot\runtimes` | `PortableRoot\instances\{instance-id}\data` and `...\cache` | `PortableRoot\backups\{instance-id}` by default, or an explicit external destination. A backup on the same removable device does not protect against loss of that device. |

The portable program mode follows the project requirement that guest and app/game state reside on a chosen PC disk while the host program can travel on USB. Full portable mode keeps the selected state on the removable root. No mode assumes a drive letter; the application resolves the selected folder and records a root identity marker for removable storage.

## Path and permission rules

- Resolve a user-selected folder to a normalized absolute path before use. Reject traversal outside its selected root, ambiguous aliases, and paths whose resolved reparse points escape the root.
- The live data, cache, system image, and backup leaf paths must remain distinct after Windows case-insensitive canonicalization. Sharing a parent directory or volume is allowed.
- Create and access state as the current user. Do not require elevation for user state, silently switch to a machine-wide path, or grant one instance access to another instance's writable data.
- Check read/write access and available space on each selected root before an operation. If a folder is unavailable or permission is insufficient, show which logical root failed and stop that operation.
- Never redirect a missing portable root to `%LOCALAPPDATA%` or another implicit fallback. Keep any shared-folder access to the guest opt-in and separately scoped.

## Low space and interrupted operations

Before an operation with a known size, compare required space with available space on the destination and preserve a configurable safety margin; no universal numeric minimum is set in this patch. If capacity is insufficient or unknown, stop before replacing existing data and explain the needed action. A future write should stage into a new temporary path on the same destination, verify it, and only then make it active. On failure, remove only its incomplete staging data; leave existing user data and backups intact.

Cache may be cleared only from its own root. Do not silently delete cache, user data, or backups to make space. A future cache-clear action should show the amount and scope first. User data must never be treated as cache.

## Removable-drive loss

Before starting a guest, verify the selected full-portable volume is present, writable, and carries the expected root identity marker. If the volume is absent, changed, read-only, or inaccessible, do not start or create a replacement tree elsewhere. If it disappears during use, request an orderly guest stop and report that storage was lost; do not claim that an in-flight write completed. Resume only after the original root is identified and checked. Do not auto-copy or migrate state to another volume.

Portable program mode may still start its host shell from USB, but it must disable guest operations until the selected host-PC state roots are available and verified.

## Backup and restore boundary

A backup includes persistent per-instance user data, required writable overlays, and metadata identifying the instance, runtime ID/version, and expected system-image digest. It references the shared immutable system image; it does not duplicate that image by default. Cache, temporary files, and unrelated instances are excluded. Backup creation is user initiated and offline; no cloud destination is implied.

A future restore must display the backup source, target instance, runtime compatibility, and data to be replaced. It must stage and validate restored data before activation, require explicit confirmation before replacing an existing instance, and preserve the prior state if validation fails. No automatic downgrade, cross-instance merge, or overwrite is allowed. Same-device backups are useful copies but are not protection from physical device loss.

## Patch 013 boundary

This patch documents logical roots, mode mapping, and failure behavior only. It does not create directories, inspect or change user files, migrate data, implement backup/restore, or launch Android. `tests/StorageLayout.Tests.ps1` checks that the design remains explicit and keeps the four storage classes distinct.

