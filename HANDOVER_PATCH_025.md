# Patch 025 handoff — 2026-12-29

Base: 411e44cfa80b0d7867d5e46abfb55832500e1cd4
Previous branch: work/patch-025-sdk-inventory-details-20261229
Repair branch: work/patch-025-trim-path-root-correction-20261229
Repair commit: e17493431dc0d73db4a876c4125fd8cb3556e5a1
PR #4 remains open and unmerged; this repair is a separate branch based on the recorded Patch 025 candidate.

## Delivered
- Preserves the SDK resolver and detailed component inventory contract.
- Replaces ambiguous TrimEnd string arguments with an explicit char array containing Windows and URI separator characters. This removes overload/binding ambiguity in path normalization before comparing ANDROID_SDK_ROOT and ANDROID_HOME.
- No SDK binaries are executed; no guest is started; no host configuration is changed.

## Verification
The prior Windows matrix failed at RuntimeDiscovery.Tests.ps1:23 in both PowerShell 5.1 and 7, including after moving fixtures beneath PSScriptRoot. The repair is source-only at this point. PowerShell was not available in this run and no CI run is yet associated with repair commit e17493431dc0d73db4a876c4125fd8cb3556e5a1. Do not mark Patch 025 accepted until both shells pass the full discovery, inventory and junction suite.

## Resume
Run the sdk-inventory workflow against repair branch work/patch-025-trim-path-root-correction-20261229. Inspect the exact SHA and both shell logs. If line 23 still fails, print only the resolver result code/source and normalized path comparison in the test diagnostics, then fix the observed cause. Runtime selection remains blocked on approved guest/license and intended-host evidence.
