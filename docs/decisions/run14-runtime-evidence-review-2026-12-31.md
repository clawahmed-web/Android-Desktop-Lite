# Run 14 — runtime evidence review

## Repository state
- Reviewed AGENTS.md, README.md, PROGRESS.md and NEXT_PATCH.md on the Run 13 runtime-manifest branch.
- Patch 018 remains deferred / NOT RUN; Patch 021 production provider remains blocked.
- The runtime manifest URL validator already rejects non-HTTPS URLs, credentials and fragments. Do not duplicate these checks.

## Current public candidate check — 2026-12-31
- EasyDroid Releases still shows v0.2.0-alpha, released 2026-12-27; no newer release was surfaced in this check.
- EasyDroid uses crosvm/WHPX and its own README points to a separate WindyDroid image source.
- The documented ARM translation licensing conflict remains unresolved. No image is approved.
- WindySha/WinDroid is a different project: it runs Windows 10 Mobile on Android, not an Android guest on Windows. It is not a candidate for this product.

## Verification boundary
The Run 13 manifest workflow run 52906699215 passed both Windows PowerShell and PowerShell 7 jobs on source/test/workflow SHA d2508e4879b1610a4d9d41992e14a081e0e11bc5. The later commit 4ab3fb9b0b20d1d05b23aa8e6bffef4ca79a2291 only added handoff documentation.
No guest image was downloaded, no terms accepted, no host settings changed and no guest boot was attempted.

## Resume
Resolve image provenance and redistribution rights first. Then obtain explicit user authorization for a reversible test on the intended Windows host. Keep the evidence gate fail-closed.