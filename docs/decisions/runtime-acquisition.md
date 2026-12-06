# Runtime artifact acquisition boundary

Patch 012 defines an offline review and confirmation gate for one explicitly selected Android guest and its manifest-linked dependencies. It does not fetch, install, or launch artifacts. The current license inventory leaves the candidates unreviewed and not evaluated for redistribution, so the current repository candidates remain blocked.

## Review and confirmation states

1. **No selection** — no candidate is inferred or preselected. An empty or malformed ID returns `INVALID_SELECTION`.
2. **Selection review** — the caller must provide a guest component ID. The manifest and license inventory are validated, and every `requiresComponentIds` dependency is included. A backend remains a separate backend entry; it cannot be selected as the Android guest.
3. **Review display** — show each selected component's type, exact name, version, architecture, source URL, download URL, manifest SHA-256, license ID and reference, license-review status, redistribution status, and unresolved proprietary-component flag. License status comes from `runtime-components.json`; manifest metadata cannot grant license or distribution rights.
4. **Blocked review** — reject missing inventory rows, mismatched license references, example-only records, or records outside the allowed inventory states (`in-progress`/`approved` review and `evaluation-only`/`approved` redistribution). Statuses in the current inventory do not meet this gate.
5. **Awaiting confirmation** — a ready review still requires a separate explicit user confirmation. Decline or missing confirmation returns without invoking the callback or changing input files.
6. **Confirmed, no provider** — with the current implementation, confirmation returns `TRANSFER_PROVIDER_UNAVAILABLE`; there is no transfer provider.
7. **Simulation only** — tests may inject a fake callback after selection, a ready review, and explicit confirmation. Its result is always marked `simulationOnly`; it is not a network transfer and cannot install or launch a guest.

The review identifies the manifest and exact component IDs and carries the displayed source and checksum metadata. It is an in-memory review, not a signed provenance receipt. No artifact or receipt is currently written to disk.

## Trust and provenance required before a real provider

The manifest SHA-256 is a pinned value, but reading it from a manifest alone does not establish that the manifest or its publisher is trustworthy. Before a real acquisition provider is added, the user-visible confirmation must include a separately trusted expected digest and its trust source (for example, an official release page or another independently verified channel). If that value disagrees with the manifest digest, block acquisition. After a future local transfer, calculate SHA-256 from the completed file and compare it with the separately trusted value before marking it verified or allowing installation.

A future provenance receipt should be stored beside the artifact and record the manifest ID, component ID/type, exact version and architecture, source and download URLs, manifest digest, separately trusted digest and its source, actual file digest, verification result/time, and license inventory statuses shown at confirmation. A manifest or checksum match alone must not imply source authenticity, license approval, or runtime compatibility. SDK terms must remain a direct user decision; this flow never accepts them.

## Patch 012 implementation boundary

`src/RuntimeAcquisition/RuntimeAcquisition.psm1` only validates in-memory inputs, builds the review, checks the explicit confirmation gate, and exposes a test-only simulated callback seam. It contains no network, transfer, filesystem-write, install, SDK acceptance, or process-launch implementation. The tests use synthetic metadata and the repository's existing unapproved inventory; they perform no external request.

