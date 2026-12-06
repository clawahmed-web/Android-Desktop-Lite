# Codex handover — Android Desktop Lite

## Current state
Repository is public and independent of the AI project. Patches 001–017, 019, and 020 are complete. Patch 018 live acceptance is deferred. Patch 021 has tested start/stop observations and deadlines. Its provider still requires the selected runtime. Patch 017 diagnostic mapper commit: a397c0f7b13f7da1754d228671b813c2ae739e1c. It maps failures without starting a process or exposing raw exception data.

## Approved scope
Build a lightweight Windows x64 application hosting a genuine Android runtime, like a more flexible BlueStacks, not a mandatory boot OS. Phone-like Android home, lock screen, notifications, quick settings, widgets, settings, recent apps, file manager, Arabic/English, portrait/landscape/tablet/desktop modes. Use a legally available upstream runtime; verify licensing, Windows hypervisor, graphics acceleration, x86/ARM compatibility and performance. No promise of 100% app compatibility. Local-first, no mandatory subscription or cloud.

Storage: installed, portable (USB program with guest/app/game/data/cache storage on chosen PC disk), and full portable modes. Small USB footprint desirable; 4 GB not guaranteed. USB boot only optional future extension.

Installer: APK, split APK/APKS/APKM, XAPK, OBB, drag/drop and batch installs, app manager, signature/version/ABI/min SDK validation, dependency diagnostics. Identify missing OBB/splits when feasible; import from phone/PC or offer authorized official/licensed downloads with version/hash checks and user consent. If unavailable, report it. Play Store optional; Lite without Google services, Google edition using legitimate images/services per terms. External stores and APK installs remain independent. Never bypass Play Integrity or anti-cheat.

Controller Studio: Xbox/PlayStation/generic controllers over USB/Bluetooth, XInput/DirectInput/HID where supported. Native controller input preferred; touch mapping where allowed. Visual draggable mapping editor, resize, opacity, analog sensitivity/dead zone, profiles per game, multiple profiles, live test, quick edit, import/export. Save & Play hides all mapping marks by default while controls keep working. Keyboard/mouse, multi-controller, FPS, recording, resolution, graphics profiles, fullscreen and vibration if supported.

Phone Link: bidirectional file/folder transfer between real phone, Windows and Android guest; explicitly authorized shared folders, touchpad/mouse, Arabic/English keyboard, mobile gamepad, screen mirroring, guest control, optional separate authorization for Windows control, app launch, clipboard/audio/notifications opt-in. LAN without internet and USB where feasible; authenticated QR pairing, encryption, device revocation, no exposed unauthenticated control. Internet remote access optional/off by default. Camera, microphone, GPS and sensors consent-based. Host must be awake.

Theme & Design Studio: icons, fonts, backgrounds, themes, lock screen, boot screen, animations, navigation, folders, quick settings and system UI where feasible; import/export. Hardware manager: safe CPU/RAM/GPU allocation, renderer, resolution/FPS profiles, Lite/Normal/Gaming/Custom modes, multi-instance and separate Windows app windows where feasible. Do not promise full native GPU performance.

Root Mode: manual per-instance switch only, OFF by default, explicit confirmation and guest restart if needed, preserve data where feasible, per-app privileges and audit if supported. Separate images if needed. No automatic root or integrity bypass.

## 200-patch roadmap
001–020 foundation and runtime evaluation; 021–040 actual Android guest integration; 041–060 compatibility and smart installer; 061–080 graphics and performance; 081–100 UI/themes; 101–120 storage/portable; 121–140 Phone Link; 141–160 gaming/controllers; 161–180 security/backups/updates/root; 181–200 testing/stability. Move high-risk gaming, Play Store and Phone Link feasibility tests earlier as needed. Generate explicit numbered tasks with acceptance criteria in ROADMAP.md.

## Agent workflow
Read this file and latest main before editing. Preserve existing changes; never reset or force-push. For each patch implement real changes, test, record changed files, commands, test results, known limitations, next steps, and commit references. Keep README.md, PROJECT_SPEC.md, ROADMAP.md, PROGRESS.md, CHANGELOG.md, NEXT_PATCH.md, KNOWN_BUGS.md, ARCHITECTURE.md, TEST_REPORT.md, USER_REQUIREMENTS.md, HANDOVER.md and patches/NNN.md current. One implementation commit per patch, push to GitHub when authorized; if using PR, record branch and PR, do not claim main updated until merged. Verify remote state. Never mark untested functionality as passed. Do not publish secrets, personal data, user APKs, proprietary runtime images or phone pairing credentials. Use GitHub as the cross-laptop source of truth. Do not modify the AI repository.

## Next patch
Patch 018 requires a non-destructive start/stop test on an approved test guest without changing boot settings. Verify that approval and host prerequisites are met first. Do not accept terms or download artifacts without explicit user approval. The live guest test is deferred until the preparation is ready. Continue independent work in roadmap order and verify it offline. Patch 019 defined the performance protocol and summary calculator. Patch 020 records a deferred runtime selection because no candidate has met the selection gates. Read NEXT_PATCH.md for the pending live acceptance and prerequisites for Patch 021.
