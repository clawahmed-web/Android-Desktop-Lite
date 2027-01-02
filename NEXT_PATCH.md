## Next checkpoint — Patch 054

Current branch: `work/patch-054-case-sensitive-lifecycle-20270102`.
Base: Patch 053 PR #40 head `f529f82d0263006d41f849d1860d80975069757b`.
Source: `66dbc096445d4f5fe0a2dc63461f00281322dd1a`.
Tests: `fcd5d91798f16e87e80d05445c579c81931ceedc`.

### Patch 054 — case-sensitive lifecycle contract
- Require lowercase instance identifiers and exact state, operation and outcome tokens.
- Add regressions for uppercase identifiers, corrupted stored IDs/states and operation tokens.
- Exact-head Windows PowerShell 5.1 / PowerShell 7 CI is pending. Do not accept until both matrix entries pass.
- Synthetic lifecycle model only. Patch 018 real guest acceptance remains NOT RUN.

### Next
1. Inspect the exact-head matrix result and both interpreter logs.
2. Repair any parser or assertion failure before starting another patch.
3. Continue runtime provider evidence and compatibility work only while licensing, provenance, host readiness and user approval gates remain satisfied.
4. Do not download or install a guest, accept terms, or alter Windows boot settings without explicit authorization.

Do not merge PRs or modify main directly. Do not automate banking, wallet or payment-app interactions.
