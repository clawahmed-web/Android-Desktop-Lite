# EasyDroid provenance correction — 2026-12-30 15:09 Africa/Cairo

## Current public-source check
The public project page is `Windy-Studio-Dev/EasyDroid`. Its README still contains a quick-start clone command naming `Windy-Xiaofei/EasyDroid`. The GitHub repository redirect/identity check previously recorded for this candidate resolves the old path to the current repository identity (repository ID 1474285512).

This resolves the owner/path provenance question; it does not validate any release binary or guest image.

## Maintainer-reported technical state
The current public README describes crosvm with WHPX on Windows, AOSP 12 images, ANGLE/gfxstream presentation, and a separate WindyAOSP image build/release source. It reports known limitations including some app crashes, game white screens, portrait-orientation issues and audio latency. These remain maintainer claims, not independent Android Desktop Lite tests.

## Required gates still open
- Pin immutable EasyDroid source and release commit.
- Read the matching WindyAOSP manifest and independently verify every image size and SHA-256.
- Review guest-image and third-party redistribution rights separately from first-party GPL source.
- Verify WHPX and firmware virtualization on the intended Windows host.
- Obtain explicit user authorization before any download, terms acceptance, installation or guest launch.
- Perform start/readiness/stop/cleanup and persistence tests only on the approved host.

## Status
No files or binaries were downloaded. No terms were accepted. No Windows setting was changed. No Android guest was launched. Patch 018 remains NOT RUN and Patch 021 provider remains BLOCKED.

## Resume
Continue with read-only inspection of the exact WindyAOSP release manifest and license notices. Do not mark the runtime selected based only on README claims.
