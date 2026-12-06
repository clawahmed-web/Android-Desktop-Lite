# 200-patch roadmap

Each patch is a separately reviewed change with its own tests, documentation, and GitHub commit. This is a plan, not a claim that any listed feature already exists. A later feasibility result may reorder a risky item, but never silently change the accepted product scope. Every patch must state its acceptance evidence and any known limitation.

## 001–020 — Foundation and runtime evaluation

- 001 — Foundation, read-only Windows host probe, tests, requirements, and runtime review. Acceptance: probe JSON and tests pass; runtime options and unknowns are recorded.
- 002 — Reproducible runtime proof-of-concept checklist. Acceptance: steps specify source, license, checksum, WHPX, boot, ADB, display, input, network, and persistence.
- 003 — Component license inventory format. Acceptance: each runtime dependency can record license, source, version, redistribution rule, and reviewer status.
- 004 — Artifact provenance and checksum verifier. Acceptance: a local test artifact passes its expected digest and a tampered artifact is rejected.
- 005 — Versioned host/runtime capability schema. Acceptance: schema validation rejects missing required fields and supports an explicit schema version.
- 006 — Safe diagnostic report format. Acceptance: report contains no username, secrets, APKs, or full personal paths.
- 007 — Windows host baseline checker. Acceptance: OS architecture and minimum requirements produce pass, fail, or unknown without changes.
- 008 — Virtualization and WHPX probe improvements. Acceptance: readable states are distinguished from elevation or management-service failures.
- 009 — Runtime candidate comparison. Acceptance: candidates are scored against license, maintenance, acceleration, graphics, and security evidence. Status: complete on main in af5ff8a; evidence is in docs/decisions/runtime-comparison.md.
- 010 — Runtime adapter contract. Acceptance: fake adapter can enumerate, start, stop, and report capabilities through tests. Status: complete on main in 9c11909; see docs/decisions/runtime-adapter-contract.md.
- 011 — Runtime manifest format. Acceptance: manifest pins source, version, architecture, digest, and license references. Status: complete on main in 788d0ca; see docs/decisions/runtime-manifest.md.
- 012 — Opt-in runtime artifact acquisition design. Acceptance: no download starts without an explicit selection and provenance is displayed. Status: complete on main in fe14668; offline review/confirmation only, with no transfer provider; see docs/decisions/runtime-acquisition.md.
- 013 — Guest storage layout design. Acceptance: paths for system, user data, cache, and backups are separate and documented. Status: complete on main in 01d4780; design only; see docs/decisions/storage-layout.md.
- 014 — Runtime launch argument validation. Acceptance: invalid paths and unsupported arguments fail before any process starts. Status: complete on main in e84c8b4; pure validation only; see docs/decisions/runtime-launch-validation.md.
- 015 — Process lifecycle model. Acceptance: start, running, stop-requested, stopped, and failed transitions are unit tested. Status: complete on main in 642d8c3; simulation-only, no real process started.
- 016 — ADB discovery policy. Acceptance: only a user-selected local guest endpoint is queried; no network scan occurs. Status: complete on main in 6887251; policy validation only, no endpoint contacted.
- 017 — Runtime diagnostic codes. Acceptance: startup failures map to stable codes with a human-readable next action. Status: complete on main in a397c0f; pure mapping only, no runtime started.
- 018 — Non-destructive runtime launch/stop spike. Acceptance: approved test guest starts and stops without altering boot settings. Status: live acceptance deferred and NOT RUN. [Start and stop procedure](tests/runtime-poc/START_STOP.md) and results template prepared. No guest selected or approved.
- 019 — Baseline performance measurement method. Acceptance: cold boot, warm boot, idle CPU/RAM, and frame timing have repeatable definitions. Status: complete. See the [protocol](docs/decisions/runtime-performance-baseline.md) and tested calculator. Measurements on a real guest are NOT RUN.
- 020 — Runtime selection gate. Acceptance: decision names chosen runtime or records a blocking reason and defers integration. Status: complete. [Decision](docs/decisions/runtime-selection.md) records four candidate blockers and defers integration.

## 021–040 — Actual Android guest integration

- 021 — Implement the selected runtime adapter. Acceptance: adapter passes contract tests and has no placeholder success path. Status: observation/deadline checks and a read-only Android Emulator reference inventory tested offline. Provider and live acceptance pending runtime selection.
- 022 — Runtime discovery. Acceptance: installed runtime version and path are detected without scanning unrelated folders.
- 023 — User-owned runtime registration. Acceptance: user can select a runtime and invalid binaries are rejected.
- 024 — Guest profile configuration. Acceptance: validated CPU, RAM, display, and storage settings survive app restart.
- 025 — Runtime process supervisor. Acceptance: exit code and standard logs are captured without leaving child processes behind.
- 026 — Local guest bridge setup. Acceptance: ADB is scoped to the selected instance and unreachable guests remain unpaired.
- 027 — First guest image setup. Acceptance: image source, digest, license, and storage use are confirmed before acquisition.
- 028 — First Android boot. Acceptance: guest reaches an observed Android-ready state on a documented host.
- 029 — Desktop guest window. Acceptance: guest can be focused, minimized, resized, and closed safely.
- 030 — Orientation and resolution control. Acceptance: supported profiles apply and unsupported values are refused.
- 031 — Guest graphics configuration. Acceptance: selected renderer is visible in diagnostics and fallback is explicit.
- 032 — Keyboard input bridge. Acceptance: text and navigation keys reach the guest in the tested layout.
- 033 — Mouse and pointer bridge. Acceptance: pointer, click, and scroll behavior is documented and tested.
- 034 — Authorized host-to-guest file transfer. Acceptance: only the selected files are copied and transfer results are reported.
- 035 — Guest persistence. Acceptance: installed app and user data remain after normal shutdown and restart.
- 036 — Guest snapshot and restore spike. Acceptance: a test snapshot restores to a verified state or reports unsupported.
- 037 — Clean guest shutdown. Acceptance: user data is flushed and process exit is confirmed.
- 038 — Crash recovery. Acceptance: a crashed guest is reported and no automatic destructive repair runs.
- 039 — Runtime update compatibility. Acceptance: upgrade preflight detects incompatible guest data and preserves a backup.
- 040 — Guest integration end-to-end check. Acceptance: provision, boot, input, install, persistence, and shutdown pass on a named host.

## 041–060 — Compatibility and smart installer

- 041 — APK metadata reader. Acceptance: package name, version, min SDK, target SDK, and ABI are reported for fixtures.
- 042 — APK signature inspection. Acceptance: valid signature is shown and malformed or unsigned packages are not marked trusted.
- 043 — ABI compatibility check. Acceptance: compatible, translated, and unsupported ABIs are distinguished.
- 044 — Minimum Android version check. Acceptance: incompatible packages are rejected before guest installation.
- 045 — APK install command wrapper. Acceptance: success requires a confirmed guest package result, not just process exit.
- 046 — APK uninstall and app inventory. Acceptance: package list matches the guest and unknown failures remain visible.
- 047 — Split APK set parser. Acceptance: required base and configuration splits are identified from fixtures.
- 048 — APKS archive reader. Acceptance: selected device configuration resolves to a complete compatible set.
- 049 — APKM archive reader. Acceptance: archive contents are validated before extraction or install.
- 050 — XAPK archive reader. Acceptance: APK and OBB files are classified without executing archive content.
- 051 — Split-set completeness validator. Acceptance: missing required splits produce a precise diagnostic.
- 052 — OBB discovery. Acceptance: expected package/version OBB files are identified without guessing download sources.
- 053 — OBB transfer. Acceptance: user-selected OBB lands in the correct guest location and is verified.
- 054 — Drag-and-drop install entry point. Acceptance: unsupported file types are rejected without starting an install.
- 055 — Batch install queue. Acceptance: each item has independent status, cancellation, and retry behavior.
- 056 — Duplicate and downgrade policy. Acceptance: existing version and signature differences are explained before replacement.
- 057 — Install dependency diagnostics. Acceptance: missing split, OBB, ABI, or API support is surfaced when detectable.
- 058 — Authorized source link workflow. Acceptance: official source and version/hash are shown and user consent precedes download.
- 059 — App manager UI. Acceptance: installed apps can be searched, launched, and uninstalled with confirmed results.
- 060 — Installer compatibility suite. Acceptance: valid, corrupt, incompatible, incomplete, and canceled fixtures all pass.

## 061–080 — Graphics and performance

- 061 — Renderer capability inventory. Acceptance: available renderers and unknown states are displayed accurately.
- 062 — Graphics settings model. Acceptance: unsupported renderer names are rejected by schema validation.
- 063 — Safe renderer selection. Acceptance: a failed renderer returns to the last known working choice.
- 064 — Frame-rate profile model. Acceptance: configured limit is enforced or clearly marked unsupported.
- 065 — Resolution profiles. Acceptance: each preset maps to actual guest dimensions and is reversible.
- 066 — Window resize performance check. Acceptance: resize events do not create runaway guest restarts.
- 067 — Frame-time telemetry. Acceptance: local measurement reports percentiles without uploading data.
- 068 — CPU allocation guard. Acceptance: guest cannot consume all host logical processors by default.
- 069 — RAM allocation guard. Acceptance: configuration cannot exceed safe available-memory thresholds.
- 070 — GPU acceleration test matrix. Acceptance: supported hardware, fallback, and known limitations are recorded.
- 071 — Graphics fallback flow. Acceptance: startup failure offers a safe fallback and preserves guest data.
- 072 — Video decode capability check. Acceptance: guest decode support is reported only after an actual test.
- 073 — Audio output path. Acceptance: guest audio can be muted and output device loss is recoverable.
- 074 — Fullscreen behavior. Acceptance: enter/exit fullscreen preserves resolution and keyboard focus.
- 075 — Multi-instance resource limits. Acceptance: launch is blocked with an actionable message when limits are exceeded.
- 076 — Gaming performance profile. Acceptance: profile changes only documented safe settings and can be reset.
- 077 — Thermal and power awareness. Acceptance: host power mode is observed without overriding user settings.
- 078 — Long-running performance soak. Acceptance: one-hour documented run has bounded memory growth or recorded blocker.
- 079 — Performance regression thresholds. Acceptance: baseline comparisons flag material regressions in CI or report.
- 080 — Graphics/performance review gate. Acceptance: advertised profiles have measured host and guest evidence.

## 081–100 — UI and themes

- 081 — Desktop shell navigation. Acceptance: core screens are reachable by keyboard and pointer.
- 082 — Arabic and English localization base. Acceptance: language switching updates all shell strings in fixtures.
- 083 — Right-to-left layout support. Acceptance: Arabic screen order, alignment, and mixed text pass visual checks.
- 084 — Phone-sized guest frame. Acceptance: phone preset opens at documented dimensions and orientation.
- 085 — Tablet and desktop profiles. Acceptance: layouts adapt without clipped primary controls.
- 086 — Home screen integration plan. Acceptance: supported runtime launcher behavior and limits are documented.
- 087 — Lock-screen policy. Acceptance: host lock and guest lock behavior are distinct and tested.
- 088 — Notification bridge. Acceptance: notification access is opt-in and can be revoked.
- 089 — Quick settings access. Acceptance: guest quick settings can be opened and dismissed without hidden host shortcuts.
- 090 — Recent-apps navigation. Acceptance: guest recent-app action is reachable and testable.
- 091 — File manager entry point. Acceptance: guest and host file boundaries are shown clearly.
- 092 — Widget display feasibility. Acceptance: a supported widget renders or a documented runtime limitation is shown.
- 093 — Theme token system. Acceptance: colors, spacing, and typography load from a validated theme definition.
- 094 — Background and icon import. Acceptance: unsupported media is rejected and original files are not modified.
- 095 — Font selection. Acceptance: user-selected fonts render in Arabic and English or show a compatibility warning.
- 096 — Navigation style options. Acceptance: supported navigation modes persist and survive guest restart.
- 097 — Theme export. Acceptance: exported package includes only selected assets and a manifest.
- 098 — Theme import validation. Acceptance: malformed packages are rejected without partial application.
- 099 — Accessibility baseline. Acceptance: contrast, scaling, keyboard navigation, and labels pass documented checks.
- 100 — UI/theme release gate. Acceptance: visual regression report covers Arabic, English, phone, and desktop layouts.
## 101–120 — Storage and portable modes

- 101 — Storage mode model. Acceptance: installed, portable, and full portable modes have validated distinct configuration values.
- 102 — User-selected data location. Acceptance: chosen path is writable and has space before any guest is created.
- 103 — Portable program layout. Acceptance: executable and guest data remain separable, with relative paths documented.
- 104 — Full portable layout. Acceptance: runtime, guest, apps, data, cache, and backups resolve on the chosen device.
- 105 — USB footprint measurement. Acceptance: measured install sizes are reported and no 4 GB promise is made.
- 106 — Storage quota warning. Acceptance: low free space warns before downloads, snapshots, or installs.
- 107 — Move guest data. Acceptance: copy, verify, switch, and rollback preserve the original until validation passes.
- 108 — Cache cleanup. Acceptance: only regenerable cache files are removed after user confirmation.
- 109 — Backup manifest. Acceptance: backup records guest version, app inventory, sizes, and checksums.
- 110 — Backup creation. Acceptance: consistent snapshot is produced or the app refuses unsafe live copying.
- 111 — Backup restore. Acceptance: restore validates version and digest before replacing data.
- 112 — Backup export/import. Acceptance: archive is portable across supported Windows machines and reports incompatibility.
- 113 — Portable drive removal. Acceptance: active guest blocks safe eject guidance until writes are flushed.
- 114 — Reconnect portable data. Acceptance: missing drive is detected and no new empty guest is silently created.
- 115 — Path and permissions checks. Acceptance: protected, network, and removable locations produce precise diagnostics.
- 116 — Data migration between modes. Acceptance: a verified migration preserves installed apps and settings.
- 117 — Storage encryption options review. Acceptance: encryption availability and key ownership are documented without hidden key storage.
- 118 — Data retention controls. Acceptance: user can inspect and delete guest data with a clear confirmation.
- 119 — Portable-mode recovery test. Acceptance: interrupted copy/restore recovers from a known checkpoint.
- 120 — Storage release gate. Acceptance: data retention, disk usage, migration, and safe-removal checks pass.

## 121–140 — Phone Link

- 121 — Phone Link threat model. Acceptance: assets, trust boundaries, pairing, permissions, and abuse cases are documented.
- 122 — Pairing identity model. Acceptance: each phone has a distinct revocable identity and no shared default secret.
- 123 — Authenticated QR pairing. Acceptance: QR data is short-lived, one-time, and binds both endpoints.
- 124 — Session encryption design. Acceptance: key exchange and cipher choices are reviewed and no plaintext control path exists.
- 125 — Local-only transport discovery. Acceptance: same-LAN discovery does not contact external services or scan unrelated networks.
- 126 — USB transport spike. Acceptance: a user-selected phone connects over USB or a verified blocker is recorded.
- 127 — LAN without internet spike. Acceptance: pairing and file transfer pass with WAN access disabled.
- 128 — Device revocation. Acceptance: revoked identity cannot establish a new session and prior credentials are invalidated.
- 129 — Permission scopes. Acceptance: file, screen, input, clipboard, audio, notifications, and host control are separate scopes.
- 130 — Shared-folder authorization. Acceptance: only explicitly selected folders are accessible and scope can be revoked.
- 131 — Bidirectional file transfer. Acceptance: size, checksum, cancellation, overwrite, and partial-transfer behavior are tested.
- 132 — Android guest transfer. Acceptance: files move between paired phone, Windows, and guest with visible provenance.
- 133 — Screen mirroring spike. Acceptance: latency, quality, and supported-device limits are measured and reported.
- 134 — Guest control. Acceptance: input is limited to the guest unless Windows-control scope is separately enabled.
- 135 — Windows-control opt-in. Acceptance: off by default, explicit authorization, visible indicator, and immediate stop control.
- 136 — Clipboard opt-in. Acceptance: clipboard sync remains off until enabled and can be paused instantly.
- 137 — Audio and notifications opt-in. Acceptance: each feed has separate consent and revocation tests.
- 138 — Mobile gamepad mode. Acceptance: phone input reaches the guest only during an authorized active session.
- 139 — Remote internet access gate. Acceptance: remote access is off by default and requires explicit secure setup.
- 140 — Phone Link release gate. Acceptance: authentication, encryption, permission, revocation, and offline-LAN tests pass.

## 141–160 — Gaming and controllers

- 141 — Controller discovery. Acceptance: attached devices are identified without collecting unrelated device data.
- 142 — XInput input path. Acceptance: supported Xbox controller buttons and axes pass a fixture/device test.
- 143 — HID/DirectInput input path. Acceptance: supported generic controllers are mapped accurately or marked unsupported.
- 144 — PlayStation controller path. Acceptance: supported USB/Bluetooth model and limitations are documented.
- 145 — Bluetooth lifecycle. Acceptance: disconnect/reconnect does not leave stuck guest inputs.
- 146 — Native Android controller forwarding. Acceptance: guest receives controller events without touch overlay when supported.
- 147 — Touch-mapping eligibility check. Acceptance: mapping is disabled for apps or contexts where it is not allowed.
- 148 — Mapping canvas. Acceptance: controls can be placed, moved, selected, and removed with keyboard and pointer.
- 149 — Mapping control types. Acceptance: tap, hold, repeated action, and analog controls serialize correctly.
- 150 — Mapping geometry and scaling. Acceptance: controls stay aligned across supported resolutions and orientations.
- 151 — Mapping appearance settings. Acceptance: size and opacity persist per profile.
- 152 — Analog sensitivity and dead zone. Acceptance: values have safe ranges and match measured input response.
- 153 — Per-game profiles. Acceptance: profile selection follows the intended app package and handles missing profiles.
- 154 — Multiple profiles per game. Acceptance: users can name, select, duplicate, and delete profiles.
- 155 — Live mapping test. Acceptance: preview input is isolated from unrelated apps and can be canceled.
- 156 — Import/export mapping profiles. Acceptance: schema and version are checked; invalid files are rejected.
- 157 — Save & Play behavior. Acceptance: mapping marks are hidden by default while assigned controls still work.
- 158 — Keyboard/mouse profiles. Acceptance: bindings persist per game and do not intercept host shortcuts unexpectedly.
- 159 — Multi-controller sessions. Acceptance: each controller maps to the correct player or an explicit unsupported state.
- 160 — Gaming release gate. Acceptance: named-device tests, mapping persistence, and allowed-use review pass.

## 161–180 — Security, backups, updates, and root

- 161 — Threat model refresh. Acceptance: runtime, installer, update, Phone Link, and data threats have owners and mitigations.
- 162 — Dependency inventory. Acceptance: every shipped dependency has a pinned version, source, and license record.
- 163 — Secret scanning. Acceptance: test fixtures and repository checks reject credentials and pairing secrets.
- 164 — Download verification. Acceptance: trusted digest/signature is checked before activation.
- 165 — Update channel manifest. Acceptance: channel, version, architecture, digest, and release notes are validated.
- 166 — Update authenticity. Acceptance: invalid or unsigned update metadata is refused without fallback bypass.
- 167 — Safe update staging. Acceptance: update is staged beside the current version and can roll back.
- 168 — Guest migration backup. Acceptance: incompatible guest update requires verified backup first.
- 169 — Security update status. Acceptance: Android patch level and runtime age are visible with source and date.
- 170 — Network exposure audit. Acceptance: listening sockets are enumerated and unnecessary exposure is blocked.
- 171 — Local API authentication. Acceptance: every privileged bridge request requires an authenticated session.
- 172 — File access audit. Acceptance: shared-folder access is scoped, logged locally, and revocable.
- 173 — Root feasibility review. Acceptance: supported runtime, data impact, security, and licensing are documented.
- 174 — Root switch state model. Acceptance: root is OFF by default and per-instance state survives restart.
- 175 — Root confirmation and restart. Acceptance: enable/disable requires confirmation and explains data/restart impact.
- 176 — Per-app root policy. Acceptance: app grants are explicit, reviewable, and revocable where runtime permits.
- 177 — Root audit view. Acceptance: supported privilege changes are visible; unsupported audit is labeled clearly.
- 178 — Integrity/anti-cheat guardrails. Acceptance: no bypass code, spoofing, or evasion guidance ships.
- 179 — Security and privacy review. Acceptance: high-risk findings are fixed or documented as release blockers.
- 180 — Security release gate. Acceptance: update, data, network, pairing, root, and secret checks pass.

## 181–200 — Testing, stability, and release

- 181 — Supported host matrix. Acceptance: each tested Windows build, CPU, GPU, and memory range has evidence.
- 182 — Clean install test. Acceptance: fresh Windows user can install and launch without undeclared prerequisites.
- 183 — Upgrade test. Acceptance: upgrade preserves settings and guest data or blocks with a clear backup path.
- 184 — Uninstall test. Acceptance: app files are removed while guest data follows the user's explicit retention choice.
- 185 — Localization regression suite. Acceptance: Arabic RTL and English layouts pass automated and visual checks.
- 186 — Installer corpus tests. Acceptance: valid, malformed, split, XAPK, OBB, and oversized fixtures are covered.
- 187 — Runtime compatibility suite. Acceptance: boot, ADB, input, network, persistence, and graphics run on named hosts.
- 188 — Phone Link security suite. Acceptance: unauthorized, revoked, expired, and replayed pairing attempts fail.
- 189 — Controller regression suite. Acceptance: button, axis, reconnect, mapping, and Save & Play checks pass.
- 190 — Storage corruption recovery. Acceptance: interrupted writes are detected and recovery does not destroy originals.
- 191 — Long-run stability suite. Acceptance: repeated boot/shutdown and overnight runs have bounded failures and recorded logs.
- 192 — Crash report privacy. Acceptance: local crash report is scrubbed and export requires user action.
- 193 — Accessibility review. Acceptance: keyboard, screen-reader labels, contrast, and scaling blockers are resolved.
- 194 — Performance release review. Acceptance: boot, idle, install, and frame-time results meet published thresholds.
- 195 — Release packaging. Acceptance: package includes required notices, checksums, and only licensed components.
- 196 — Release signing. Acceptance: signature verifies on a clean host and signing keys remain outside the repository.
- 197 — Release notes and known issues. Acceptance: every user-visible change and limitation is documented.
- 198 — Cross-device handover rehearsal. Acceptance: a clean checkout can identify current patch, tests, commit, and next task.
- 199 — Final security and compatibility audit. Acceptance: open blockers are reviewed and no unsupported claim remains.
- 200 — 1.0 release gate. Acceptance: all mandatory criteria pass, licensed artifacts are accounted for, and unresolved risks are explicit.

## Change control

If a runtime candidate fails a legal, security, or technical gate, pause dependent integration patches and update this plan with evidence. Do not mark a blocked or untested patch complete. Keep the next actionable patch in NEXT_PATCH.md.
