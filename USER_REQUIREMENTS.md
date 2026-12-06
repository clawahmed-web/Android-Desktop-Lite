# User requirements

This file records the approved product intent. It does not claim that features have been implemented.

| Area | Requirement | Acceptance evidence required |
|---|---|---|
| Windows host | Lightweight Windows x64 app hosting a genuine Android guest; Windows remains the normal boot OS. | Fresh install launches and stops a documented guest without changing the boot configuration. |
| Android UI | Home, lock, notifications, quick settings, widgets, settings, recents, and file manager. | UI checks pass for each implemented screen and its supported guest API level. |
| Localization | Arabic and English; right-to-left handling where appropriate. | Localized UI and layout tests cover both languages. |
| Display | Portrait, landscape, phone, tablet, and desktop profiles where supported. | Orientation and resize checks pass on documented profiles. |
| Runtime | Legal upstream source; evaluate licensing, hypervisor, acceleration, x86/ARM, maintenance, and performance. | Runtime decision record cites current primary sources and records a reproducible proof of concept. |
| App install | APK, split APK/APKS/APKM, XAPK, OBB, drag/drop, batch, app manager, signature/version/ABI/min SDK checks. | Installer tests cover valid, invalid, incomplete, and incompatible packages without falsely reporting success. |
| Dependencies | Identify missing OBB/splits where feasible; allow authorized import or licensed official downloads. | Missing dependency is surfaced with provenance and user consent. |
| Google services | Lite without Google services; Google edition only with legitimate licensed images and services. | Separate builds and a documented licensing review. |
| Security checks | No Play Integrity or anti-cheat bypass. | Threat review and tests show no bypass code or claims. |
| Controllers | Xbox, PlayStation, generic USB/Bluetooth; native input preferred; mapping only where permitted. | Device matrix and mapping tests record actual supported hardware. |
| Controller profiles | Draggable mapping, size, opacity, sensitivity, dead zone, per-game profiles, live test, import/export. | Profile round-trip and interaction tests pass; Save & Play hides mapping marks by default. |
| Phone Link | Consent-based transfer, sharing, touchpad, keyboard, gamepad, mirroring, control, app launch, opt-in clipboard/audio/notifications. | Authenticated pairing, permission, revocation, and transfer tests. |
| Phone Link transport | USB and same-LAN without internet where feasible; remote internet access off by default. | Offline LAN and USB test reports plus an explicit remote-access setting check. |
| Sensors | Camera, microphone, GPS, and sensors require consent. | Permission and revoke tests for each exposed sensor. |
| Themes | Import/export of supported visual customization. | Round-trip and visual regression tests for each supported customization. |
| Hardware | Safe CPU/RAM/GPU allocation, renderer, resolution/FPS, named profiles, multi-instance and separate windows where feasible. | Resource-limit and stability tests on documented hardware. |
| Storage | Installed, portable, and full portable modes; small USB footprint desirable, 4 GB not guaranteed. USB boot optional. | Reopen and data-retention tests for each mode; measured footprint documented. |
| Root | Manual per-instance switch, OFF by default, confirmation, restart where needed, preserve data where feasible. | State and restart tests; no automatic root or integrity evasion. |
| Data handling | Local-first; no mandatory cloud or subscription. Keep user data and proprietary assets out of GitHub. | Network/telemetry review and repository secret/content checks. |
| Quality | Patch-by-patch tests, docs, limitations, next step, and GitHub commit reference. | Each patch record contains commands, results, commit link, known gaps, and next patch. |
## Current implementation status

These requirements remain planned. Patch 009 compares runtime candidates but approves none for licensing or redistribution. Patch 010 adds a simulation-only adapter contract, Patch 011 metadata validation, Patch 012 an offline acquisition review, Patch 013 a storage design, Patch 014 launch-request validation, and Patch 015 simulation-only lifecycle modeling and Patch 016 offline ADB endpoint selection policy and Patch 017 static startup diagnostic mappings. Patch 019 defines a repeatable performance baseline and a calculator for recorded samples. Patch 020 records the evidence required before choosing a runtime. Patch 021 preparation verifies readiness and exit observations and their deadlines with synthetic callbacks. An optional inventory reports installed reference package metadata. A production transfer provider, path manager, process adapter, and Android guest are pending. No Android guest POC has run, so no Android UI, app install, controller, Phone Link, portability, or root feature is available yet.
