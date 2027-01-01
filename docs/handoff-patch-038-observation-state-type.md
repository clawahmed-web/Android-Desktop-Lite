# Patch 038 — observation state scalar guard

- Branch: `work/patch-038-observation-state-type-20270101`
- Implementation commit: `426be8f7013b1b4a712956e0cf12164cd2b1dabe`
- Change: added a synthetic regression where the guest observation returns `state = @('ready')`. The runtime contract must reject collection-valued state even when the collection contains a valid token.
- Scope: test-only contract hardening; no production guest/backend selected, downloaded, installed, or launched.
- Verification: exact-head Windows PowerShell 5.1 / PowerShell 7 CI must complete before acceptance. No local PowerShell execution is claimed.
- Safety: no Windows boot settings, Android security controls, banking apps, wallets, or payment apps are touched.
- Resume: inspect the workflow run for this exact commit; repair only if the test exposes a contract defect.
- Patch 018 remains NOT RUN pending user-approved guest/backend and intended Windows host evidence.
