# Patch 025 handoff — 2026-12-29

Base: 411e44cfa80b0d7867d5e46abfb55832500e1cd4
Repair branch: work/patch-025-trim-path-root-correction-20261229
Path-normalization repair: e17493431dc0d73db4a876c4125fd8cb3556e5a1
Diagnostic test update: 7844dd00be4d1271cbf22f4fa6c2e268b0b0a7d8
Latest exact source SHA: 7844dd00be4d1271cbf22f4fa6c2e268b0b0a7d8
PR #5 is open and unmerged; PR #4 remains open and is the base candidate.

## Delivered
- RuntimeDiscovery.psm1 preserves the resolver and component inventory contracts.
- Path normalization now passes an explicit char array to TrimEnd for slash and backslash.
- RuntimeDiscovery.Tests.ps1 reports the resolver's structured code/source when the matching environment-variable case fails, rather than only a generic assertion.
- No SDK binary is executed; no guest is started; no host configuration is changed.

## Verification
Earlier Windows matrix runs failed in both PowerShell 5.1 and 7 at the matching environment-variable assertion. The source repair and diagnostics are committed but have not been executed in this run. The exact-head CI status for 7844dd00be4d1271cbf22f4fa6c2e268b0b0a7d8 must be checked. Do not accept Patch 025 until both shells pass discovery, inventory and junction tests.

## Resume
Inspect exact-head sdk-inventory logs for SHA 7844dd00be4d1271cbf22f4fa6c2e268b0b0a7d8. Use the emitted resolver code/source to isolate path validation vs environment comparison. Fix the observed cause before Patch 026. Runtime selection remains blocked on approved guest/license and intended-host evidence.
