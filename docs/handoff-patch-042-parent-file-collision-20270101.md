# Patch 042 — Existing-file parent path collision

Branch: `work/patch-042-parent-file-collision-20270101`
Base: Patch 041 at `d27ada2a01e8729fe18f3f6dffe8ec16657e825d`

## Change
Added a regression to `tests/HostProbe.Output.Tests.ps1` for an output path whose parent component is an existing regular file. The writer must fail, preserve the existing file contents, and leave no sibling temporary or backup files.

## Verification
- Test commit: `862972dc7d3e0898b75762afe5cfd35b533bb4df`.
- Exact Windows PowerShell 5.1 / PowerShell 7 matrix passed on code/test SHA `862972dc7d3e0898b75762afe5cfd35b533bb4df` in GitHub Actions run [53140531795](https://github.com/clawahmed-web/Android-Desktop-Lite/actions/runs/53140531795). The docs-updated branch HEAD is `3a52d1247d54bffa85986b0b4556538c18dc10f4`; the final commit only adds this handoff.
- This is synthetic host filesystem coverage only. No Android guest/provider was selected, installed or launched; Patch 018 remains NOT RUN.

## Resume
Inspect the exact-head matrix result. If it fails, inspect the PowerShell 5.1 and 7 logs independently and correct only the failing behavior. Do not broaden this patch into guest acquisition, installation, or host configuration.
