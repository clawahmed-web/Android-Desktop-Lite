# Patch 058 handoff — EasyDroid release digest evidence regression — 2027-01-02

- Repository: clawahmed-web/Android-Desktop-Lite.
- Branch: work/patch-058-easydroid-release-evidence-20270102.
- Base: Patch 055 documentation head 66033027937a67dc7aad272c19d3597f883d9256.
- Test commit: c13b1d6e23f96441d102a8804c8925515ef1155a.
- Added assertions in tests/RuntimeCandidateComparison.Tests.ps1 that the published EasyDroid v0.2.0-alpha installer SHA-256 is present exactly, has 64 uppercase hexadecimal characters, and is explicitly described as not independently recomputed; the decision record must also say the installer was not downloaded.
- This regression validates documentation/evidence labeling only. It does not verify the digest against an artifact, inspect installer contents, establish redistribution rights, or prove runtime compatibility.
- CI has not yet been observed for the final PR head. Do not claim success until both Windows PowerShell 5.1 and PowerShell 7 logs complete successfully.
- EasyDroid remains unreviewed/not-evaluated and unselected. No installer or guest image downloaded, no terms accepted, no host setting changed, and no guest launched. Patch 018 remains NOT RUN.
- Next: inspect exact-head CI, fix failures before additional work, then inspect upstream release/build manifests and WindyAOSP image provenance without downloading artifacts unless explicitly approved.

- Follow-up documentation fix: `c8552f5904ed6eb01a233583b3ffb467215158d7` adds the exact upstream digest to the decision record and explicitly states it was not independently recomputed and the installer was not downloaded. This addresses the regression's expected evidence strings. Exact-head CI still pending.
