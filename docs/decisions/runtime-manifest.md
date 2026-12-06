# Runtime artifact manifest format

Patch 011 defines metadata for artifacts that may be evaluated later. A manifest identifies Android guests and virtualization backends as separate component types. A backend such as QEMU does not satisfy the required guest component by itself.

## Required metadata

Each component pins its ID, name, type, version, architecture, HTTPS source and download URLs, SHA-256 digest, and license identifier/reference. Optional requiresComponentIds values link component dependencies within the same manifest. The validator checks duplicate IDs, missing dependency references, and that at least one Android guest is present.

The manifest carries only license references. It does not store license-review or redistribution-approval status; those remain in runtime-components.json, the project license inventory. The manifest validator checks internal consistency, not whether an upstream license page is accurate or whether the digest matches a file.

## Synthetic example

examples/runtime-manifest.example.json is intentionally not a usable artifact manifest. It sets exampleOnly=true, uses reserved example.invalid URLs, a zero digest, and an explicit fake license ID. The validator rejects these placeholders when exampleOnly is false. Never download the example URLs or treat the manifest as a selected runtime.

## Validation

- Schema: docs/schemas/runtime-manifest.schema.json
- PowerShell validator: src/RuntimeManifest/RuntimeManifest.psm1
- CLI: pwsh -NoProfile -File tools/Test-RuntimeManifest.ps1 -ManifestPath <path>

A passing result means only that the record follows the format. It does not prove provenance, file integrity, security, licensing, redistribution rights, or runtime compatibility. Patch 011 performs no download, installation, SDK acceptance, or guest launch.
