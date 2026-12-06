# Android Desktop Lite

A Windows x64 desktop host for a genuine Android guest runtime.

## Current status

Patches 001 and 002 are complete on GitHub main. Patch 003 adds a read-only host capability report, a runtime feasibility and proof-of-concept plan, and a component license inventory with a validator. The repository still does not contain or launch an Android guest. The runtime choice remains open pending a real, licensed, reproducible proof of concept.

The requirements and limits are in PROJECT_SPEC.md and USER_REQUIREMENTS.md. The implementation plan is in ROADMAP.md. Verified patch state and next task are in PROGRESS.md and NEXT_PATCH.md.

## Planned product

- Android home, lock screen, notifications, quick settings, widgets, settings, recent apps, and file manager.
- Arabic and English UI, portrait and landscape, phone, tablet, and desktop layouts.
- APK, split APK, XAPK, and OBB install and management flows with validation and clear dependency diagnostics.
- Optional Google services only through properly licensed images and terms.
- Phone Link for consent-based transfer, screen sharing, and device control.
- Controller profiles, touch mapping, keyboard and mouse input, and performance profiles.
- Installed, portable, and full portable storage modes.
- Optional per-instance root, disabled by default, with explicit consent and no integrity bypass.

These are roadmap requirements, not available features today.

## Run the host capability probe

PowerShell 7 or Windows PowerShell can run the read-only report:

~~~powershell
pwsh -NoProfile -File tools/Get-HostCapabilities.ps1
~~~

The report is JSON. It does not download software, change Windows settings, enable virtualization, or send telemetry. Queries that need unavailable management services or elevated access are reported as unknown.

To write a report to a chosen local file:

~~~powershell
pwsh -NoProfile -File tools/Get-HostCapabilities.ps1 -OutputPath .\host-capabilities.json
~~~

## Run checks

~~~powershell
pwsh -NoProfile -File tests/HostProbe.Tests.ps1
pwsh -NoProfile -File tests/RuntimePocPlan.Tests.ps1
pwsh -NoProfile -File tests/LicenseInventory.Tests.ps1
pwsh -NoProfile -File tools/Test-LicenseInventory.ps1
~~~

## Safety and scope

This project does not promise compatibility with every Android app. It will not bypass Play Integrity, anti-cheat, or app security checks. Google services, proprietary runtime images, user APKs, and phone-pairing credentials must not be committed to this repository.