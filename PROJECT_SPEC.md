# Project specification

## Delivery status

The product areas below are approved requirements, not implemented features. Patches 001–017 include host reports, runtime evidence, simulation-only adapter and metadata contracts, offline acquisition review, storage design, pure launch-request validation, an in-memory lifecycle model, an offline ADB endpoint selection policy, and startup diagnostic mappings. Patch 019 defines the runtime performance protocol and implements a summary calculator. A production runtime adapter, transfer provider, path manager, and Android guest are pending. The Android guest POC and target-host performance measurements remain NOT RUN. Patch 020 records why runtime selection and integration are deferred. Patch 021 preparation requires observed readiness or exit before the deadline for a Runtime-mode success result. A read-only Android Emulator inventory helps identify a reference SDK and guest. A provider for the selected runtime is pending.

## Product goal

Build a lightweight Windows x64 desktop application that hosts a genuine Android runtime in a window. It must not require replacing or booting Windows. The host should be local-first, work without a mandatory subscription or cloud account, and keep runtime and app data under user-controlled storage.

## Product areas

### Android experience

Provide a phone-like home screen, lock screen, notifications, quick settings, widgets, Android settings, recent apps, and a file manager. Support Arabic and English, portrait and landscape, and phone, tablet, and desktop display profiles where the selected runtime supports them.

### Runtime and compatibility

Use a legally distributable runtime or a user-installed runtime whose license permits the intended use. Evaluate Windows hypervisor support, graphics acceleration, x86 and ARM application compatibility, API level, security updates, performance, and maintenance. Do not claim 100 percent app compatibility. The host must surface known gaps.

### App installation

Support APK, split APK, APKS, APKM, XAPK, OBB, drag and drop, and batch install. Validate signatures, versions, ABI, minimum Android version, required splits, and dependencies when the format exposes that information. Provide an app manager. If an OBB or split is missing, identify it when feasible and explain how the user can supply it from an authorized source. Never fetch paid or copyrighted app data without the user's consent and a legitimate source.

### Services and stores

Keep a Lite configuration without Google services. A Google-enabled configuration may be offered only with images and services licensed for that use. External stores and direct APK installs remain independent. Do not bypass Play Integrity or anti-cheat.

### Controller Studio and gaming

Support Xbox, PlayStation, and generic controllers over USB or Bluetooth where Windows and the guest expose them. Prefer native Android controller input. Offer touch mapping only where allowed: a draggable editor, size, opacity, analog sensitivity, dead zone, game-specific profiles, live test, import, and export. Save & Play hides mapping marks by default while the mapping remains active. Keyboard and mouse, multi-controller, FPS display, recording, resolution, graphics profiles, fullscreen, and vibration are conditional on runtime and host support.

### Phone Link

Offer bidirectional file and folder transfer between a real phone, Windows, and the Android guest; explicitly authorized shared folders; touchpad and mouse; Arabic and English keyboard; optional gamepad; screen mirroring; guest control; app launch; and opt-in clipboard, audio, and notifications. USB and same-LAN operation should work without internet where feasible. Pair with an authenticated QR flow, encrypt sessions, and support device revocation. Remote internet access is off by default. Camera, microphone, GPS, and sensors require consent. The host must remain awake during a session.

### Themes and hardware

Allow import/export of icons, fonts, backgrounds, themes, lock and boot screens, animations, navigation, folders, quick settings, and system UI only where the runtime permits it. Provide safe CPU, RAM, renderer, resolution, FPS, Lite/Normal/Gaming/Custom, multi-instance, and separate-window controls where feasible. Do not promise native GPU performance.

### Root

Root is a manual per-instance option, off by default, with an explicit confirmation and restart if required. Preserve guest data where feasible. Per-app privileges and audit are conditional on runtime support. Never enable root automatically or use it to evade app checks.

## Storage and portability

Support installed mode, portable program mode with guest/app/game/data/cache storage on a chosen PC disk, and full portable mode. Keep USB footprint small where feasible; do not promise a 4 GB limit. USB boot is an optional future extension, not a requirement for the Windows-hosted product.

## Engineering constraints

- Windows x64 is the first host target.
- Do not overwrite user data, repartition disks, enable Windows features, install drivers, or accept third-party license terms without a clear user-controlled step.
- Treat runtime images, Google services, game files, APKs, and pairing keys as user data, not repository assets.
- Keep downloads opt-in, verify hashes and signatures when available, and state the source and license.
- Record actual test outcomes and blockers. A capability probe is diagnostic; it is not an emulator or proof of runtime compatibility.
