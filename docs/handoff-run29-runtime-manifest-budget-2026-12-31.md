# Android Desktop Lite — Run 29 handoff

Branch: work/run29-manifest-component-limit-20261231
Base: PR #8 head 283baf45260a89d8fca9bb1b88ed94b3cd596c36. PR #8 remains open and unmerged.

Changes:
- RuntimeManifest.psm1 now rejects manifests with more than 128 components.
- HTTPS URL validation now rejects whitespace/control characters, malformed absolute URIs, user-info and fragments while allowing valid query strings.
- runtime-manifest.schema.json sets components.maxItems=128.
- RuntimeManifest.Tests.ps1 covers the 129-component rejection and URI reject/accept cases.

Verification:
- PowerShell 5.1 and 7 were not executed. No new exact-head CI run was returned for PR #8's head; this branch's new commits have not been tested.
- No guest image was downloaded, no terms accepted, no host settings changed, and no Android guest launched.

Resume:
1. Run tests/RuntimeManifest.Tests.ps1 on Windows PowerShell 5.1 and PowerShell 7.
2. Verify JSON Schema and PowerShell module agree on the 128-component limit.
3. Resolve guest image provenance and redistribution licensing before runtime selection; Patch 018 remains NOT RUN and Patch 021 provider remains BLOCKED.
