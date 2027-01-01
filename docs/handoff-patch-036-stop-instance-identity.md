# Patch 036 — stop guest-instance identity regression (2027-01-01)

Implementation commit: `18e146fb4446c05bb481b6e2dc50201d5ab1a02e`.

Added a distinct negative contract case in `tests/RuntimeAdapter.Observation.Tests.ps1`: Start first receives a matching ready observation, then Stop receives an exited observation carrying a different guest instance ID. Stop must fail closed with `INVALID_ADAPTER_RESPONSE`.

This is synthetic adapter coverage only. It does not prove a real Android guest can start or stop. Patch 018 remains NOT RUN and runtime selection remains deferred pending exact guest/backend provenance, licensing, redistribution and intended Windows-host evidence.

Resume: inspect the exact-head Runtime Adapter PowerShell matrix on the implementation SHA, including both Windows PowerShell 5.1 and PowerShell 7. Fix any failure before extending the contract.
