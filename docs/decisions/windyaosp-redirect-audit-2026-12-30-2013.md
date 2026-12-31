# WindyAOSP redirect identity audit — 2026-12-30 20:13 Africa/Cairo

## New evidence
A GitHub API request to:

`https://api.github.com/repos/Windy-Studio-Dev/WindyAOSP`

returned HTTP 301 with a redirect target of:

`https://api.github.com/repositories/1484774908`

The same redirect was returned for the releases collection URL. This is evidence that the old owner/path has moved, but the current canonical owner/name and release listing were not resolved in this run because the connected GitHub fetch operation rejected the numeric repository endpoint as an unsupported URL.

## What is and is not established
- EasyDroid's README still identifies WindyAOSP as the separate image/release source.
- The old WindyAOSP path resolves to GitHub repository ID `1484774908`.
- The canonical full_name, default branch, latest immutable release, exact manifest path and per-image SHA-256 values remain unverified.
- No guest image or installer was downloaded.
- No license or redistribution approval is inferred from source availability.
- No Windows setting was changed and no guest was launched.

## Resume
1. Resolve repository ID `1484774908` to its current canonical full_name using an authoritative GitHub repository metadata response.
2. Read the default branch and locate the exact `manifest.json` path from that repository.
3. Pin an immutable release/tag and record all ten image names, sizes and SHA-256 values.
4. Review the image and third-party license notices independently.
5. Keep Patch 018 NOT RUN and the Patch 021 production provider BLOCKED until host evidence and explicit user authorization exist.

This is provenance research only; it is not runtime approval.
