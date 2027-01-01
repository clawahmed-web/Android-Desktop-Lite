# Android Desktop Lite — Patch 034 handoff
Date: 2027-01-01 (Africa/Cairo)

- Branch: `work/patch-034-stop-observation-identity-20270101`
- Parent: Patch 033 head `f5309283459265db251bad2da570db9525e28fca`.
- Test commit: `e1ea787e2580f7047cda47625e90f2b78522cd97`.
- Added synthetic regression: Stop must reject an `exited` observation for a different candidate after a valid start.
- PR: #18. Exact-head workflow lookup returned no run at the first check; no test result is claimed.
- Resume: inspect whether the Windows PowerShell 5.1 / PowerShell 7 workflow starts; run exact SHA and fix failures. No production guest was selected or launched; Patch 018 remains NOT RUN.
