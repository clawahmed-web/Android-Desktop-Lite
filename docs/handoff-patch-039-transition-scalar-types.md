# Patch 039 — strict transition scalar types

- Base: Patch 038 exact head da9cdcc66f2d969254d919bbeca5e5be7ac7d4f8.
- Changed RuntimeAdapter.psm1 so transition success/code/state types are checked before conversion or token validation.
- Added synthetic tests for collection-valued code and state; both must fail closed with INVALID_ADAPTER_RESPONSE.
- Updated PROGRESS.md.
- No local PowerShell execution is claimed. Exact-head Windows PowerShell 5.1 and PowerShell 7 CI is required.
- No production Android guest/backend was selected, installed or launched. Patch 018 remains NOT RUN.
- Resume from the final branch SHA: inspect the runtime adapter matrix, repair failures, then keep the runtime provenance/licensing/host approval gate intact.
