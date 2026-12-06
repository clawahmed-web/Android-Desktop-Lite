# Test report

## Patch 001 — 2026-12-06

### Automated checks

| Check | Result | Evidence |
|---|---|---|
| Host probe unit-style test | PASS | pwsh -NoLogo -NoProfile -File tests/HostProbe.Tests.ps1; field mapping, JSON round-trip, and null/unknown handling passed. |
| Host capability report | PASS | pwsh -NoLogo -NoProfile -File tools/Get-HostCapabilities.ps1; emitted valid JSON and returned exit code 0. |
| Host report JSON parse | PASS | Test script converted report JSON back to an object and checked schemaVersion. |
| Android runtime boot | NOT RUN | No Android SDK tools or guest image are installed. |
| WHPX/firmware virtualization | BLOCKED | Elevation and CIM access unavailable in this execution environment. |
| Graphics adapter query | BLOCKED | CIM access unavailable. |
| Performance/app compatibility | NOT RUN | No guest runtime is present; no claim is made. |

### Notes
The report does not enable virtualization, install drivers, download a guest, modify boot settings, or transmit telemetry. Unknown values remain null and include a limitation message.