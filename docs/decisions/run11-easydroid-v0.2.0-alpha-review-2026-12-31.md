# Run 11 — EasyDroid v0.2.0-alpha review

Date: 2026-12-31 03:13 Africa/Cairo

## New public release evidence
The official EasyDroid Releases page now lists `v0.2.0-alpha`, released 2026-12-27, commit prefix `38a2906`. The release notes report fixes for the embedded emulator window, global mouse capture, crosvm host-GL concurrency, keyboard injection and resolution presets. The notes claim an 18/18 `easydroid-smoke --soak 60` pass and two crosvm/APK soak rounds that remained alive.

The same release explicitly lists unresolved issues:
- Android 12 recent-apps/QuickStep incompatibility.
- ARM application startup failure in Houdini for a named test case.
- Missing x86_32 ABI.
- Some app installation verification failure.
- Drag/drop/joystick canvas editing is not complete.

The release asset is a 321.44 MiB x64 NSIS installer with published SHA-256:
`D3A131488BA5F81E9581B9060D8CDEE7690D9C5F6E517D35739A1E74C5C23CA0`.

## Project decision
This is materially newer evidence than the previously reviewed v0.1.0-alpha. It improves the candidate's relevance but does not approve it for this project:
- Release is still a prerelease.
- No installer was downloaded or locally hash-verified here.
- No guest image manifest was fetched or verified.
- Licensing and redistribution review for the AOSP image and proprietary ARM translation components remains open.
- No target Windows host WHPX test, boot, persistence, graphics, input or performance test was run for Android Desktop Lite.

## Resume
1. Fetch the official v0.2.0-alpha release metadata and immutable asset digest again before any acquisition.
2. Obtain and review the exact WindyAOSP manifest, including per-file sizes and SHA-256 values.
3. Resolve the licensing/redistribution conflict in writing.
4. Keep Patch 018 live guest acceptance NOT RUN until a user-approved guest and intended Windows host are available.
5. Re-evaluate Patch 021 provider only after provenance, license, host, performance and explicit approval gates pass.

No artifacts were downloaded, no terms accepted, no Windows settings changed, and no guest launched. This is a research/decision update, not a runtime test.
