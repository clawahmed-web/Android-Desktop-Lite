# Patch 030 handoff — bounded runtime candidate stream

Branch: `work/patch-030-stream-candidate-cap-20270101`.

Implementation commit: `0e69abb547abec5606b66410fbcfaba7f5ea96af`.
Progress update commit: `40ea188486d294dc7f852d0f15cd823b6ec8c867`.
Next-patch update commit: `234fea5c3f9a6ef8ef51cbb858cda01648eea87e`.

`Get-AndroidDesktopLiteRuntimeCandidates` now pipes adapter output through `Select-Object -First 257` before materialization. The existing 256-item limit rejects the first over-limit item. The 257-candidate simulation regression remains the boundary check.

PR #14 is draft and stacked on Patch 029. GitHub Actions run `53067339977` passed on implementation commit `0e69abb547abec5606b66410fbcfaba7f5ea96af`; documentation commits were pushed afterward and must not be described as tested on that same SHA. No production Android guest was selected, installed or launched. Patch 018 remains NOT RUN. Resume by triggering/inspecting CI on the final PR head, then resolve approved guest/backend provenance before live guest operation.