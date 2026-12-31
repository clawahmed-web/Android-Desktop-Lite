# Android Desktop Lite — Run 29 handoff

Branch: work/run29-manifest-component-limit-20261231
Base: PR #8 head 283baf45260a89d8fca9bb1b88ed94b3cd596c36. PR #8 remains open and unmerged.

Changes:
- RuntimeManifest.psm1 rejects manifests with more than 128 components.
- HTTPS URL validation rejects whitespace/control characters, malformed absolute URIs, user-info and fragments while allowing valid query strings.
- runtime-manifest.schema.json sets components.maxItems=128.
- RuntimeManifest.Tests.ps1 preserves the existing schema/sample/CLI and manifest regression checks and adds the 129-component budget plus URI reject/accept cases.
- .github/workflows/runtime-manifest-validation.yml runs the manifest test script on Windows PowerShell 5.1 and PowerShell 7 for this branch and matching PR changes.

Verification:
- PowerShell 5.1 and 7 have not yet been observed completing on this branch. Workflow presence is not a passing test.
- No guest image was downloaded, no terms accepted, no host settings changed, and no Android guest launched.

Resume:
1. Inspect Actions runs for the exact latest branch SHA and both matrix jobs.
2. If either job fails, fetch its logs, repair the issue and rerun only the failed job after confirming the source SHA.
3. Resolve guest image provenance and redistribution licensing before runtime selection; Patch 018 remains NOT RUN and Patch 021 provider remains BLOCKED.
