# Patch 030 handoff — bounded runtime candidate stream

Branch: `work/patch-030-stream-candidate-cap-20270101`.

`Get-AndroidDesktopLiteRuntimeCandidates` now pipes the adapter enumerator through `Select-Object -First 257` before array materialization. The existing 256-item acceptance limit rejects the 257th item. This avoids collecting an arbitrarily long output stream before checking the cap.

The existing 257-candidate simulation regression remains the boundary test. Await exact-head CI on both Windows PowerShell 5.1 and PowerShell 7. No real Android guest was selected, installed or launched. Patch 018 remains NOT RUN. Resume by inspecting exact SHA CI, then resolve approved runtime/backend provenance before any live guest operation.
