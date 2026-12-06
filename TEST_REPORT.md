# Test report

## Patch 002 — 2026-12-06

| Check | Result | Evidence |
|---|---|---|
| Runtime POC plan lint | PASS | pwsh -NoLogo -NoProfile -File tests/RuntimePocPlan.Tests.ps1; required candidates, test dimensions, stop conditions, and user-controlled license handling passed. |
| Actual runtime POC | NOT RUN | No SDK tools or guest image are installed; virtualization state is unknown. |
| License acceptance | NOT PERFORMED | Any SDK agreement remains for the user to accept directly. |
| Runtime download/install | NOT PERFORMED | The plan does not download or install any software. |

## Patch 001 — 2026-12-06

| Check | Result | Evidence |
|---|---|---|
| Host probe unit-style test | PASS | pwsh -NoLogo -NoProfile -File tests/HostProbe.Tests.ps1; field mapping, JSON round-trip, and null/unknown handling passed. |
| Host capability report | PASS | pwsh -NoLogo -NoProfile -File tools/Get-HostCapabilities.ps1; emitted valid JSON and returned exit code 0. |
| Roadmap numbering check | PASS | 200 unique patch IDs from 001 through 200. |
| Runtime boot | NOT RUN | No guest image or Android SDK tools are installed. |

Unknown host capabilities remain null and include limitation messages. No system settings were changed and no telemetry was sent.