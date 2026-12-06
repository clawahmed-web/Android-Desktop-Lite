# فهرس الباتشات الـ200

هذا الفهرس يجمع أرقام الباتشات وأهدافها وشروط قبولها من [خارطة الطريق الأصلية](../ROADMAP.md). أسماء المهام وشروط القبول بالإنجليزي زي ما هي مسجّلة في الخطة. [سجل التنفيذ](WORK_LOG.md) فيه ملخص عربي للتغييرات الفعلية والاختبارات وروابط الـcommits.

الحالة عند إعداد الأرشيف يوم 6 ديسمبر 2026، استنادًا إلى [f86f537](https://github.com/clawahmed-web/Android-Desktop-Lite/commit/f86f537854ea934a6572428889592e92dc695151). فيه **19 مكتمل، 2 مفتوحين وفيهم تجهيزات موثّقة، و179 مخطط لهم**. الإجمالي المتبقي **181**.

## 001–020 · الأساس وتقييم بيئة التشغيل

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 001 | Foundation, read-only Windows host probe, tests, requirements, and runtime review | probe JSON and tests pass; runtime options and unknowns are recorded. | مكتمل حسب نطاقه | [001.md](001.md) |
| 002 | Reproducible runtime proof-of-concept checklist | steps specify source, license, checksum, WHPX, boot, ADB, display, input, network, and persistence. | مكتمل حسب نطاقه | [002.md](002.md) |
| 003 | Component license inventory format | each runtime dependency can record license, source, version, redistribution rule, and reviewer status. | مكتمل حسب نطاقه | [003.md](003.md) |
| 004 | Artifact provenance and checksum verifier | a local test artifact passes its expected digest and a tampered artifact is rejected. | مكتمل حسب نطاقه | [004.md](004.md) |
| 005 | Versioned host/runtime capability schema | schema validation rejects missing required fields and supports an explicit schema version. | مكتمل حسب نطاقه | [005.md](005.md) |
| 006 | Safe diagnostic report format | report contains no username, secrets, APKs, or full personal paths. | مكتمل حسب نطاقه | [006.md](006.md) |
| 007 | Windows host baseline checker | OS architecture and minimum requirements produce pass, fail, or unknown without changes. | مكتمل حسب نطاقه | [007.md](007.md) |
| 008 | Virtualization and WHPX probe improvements | readable states are distinguished from elevation or management-service failures. | مكتمل حسب نطاقه | [008.md](008.md) |
| 009 | Runtime candidate comparison | candidates are scored against license, maintenance, acceleration, graphics, and security evidence. | مكتمل حسب نطاقه | [009.md](009.md) |
| 010 | Runtime adapter contract | fake adapter can enumerate, start, stop, and report capabilities through tests. | مكتمل حسب نطاقه | [010.md](010.md) |
| 011 | Runtime manifest format | manifest pins source, version, architecture, digest, and license references. | مكتمل حسب نطاقه | [011.md](011.md) |
| 012 | Opt-in runtime artifact acquisition design | no download starts without an explicit selection and provenance is displayed. | مكتمل حسب نطاقه | [012.md](012.md) |
| 013 | Guest storage layout design | paths for system, user data, cache, and backups are separate and documented. | مكتمل حسب نطاقه | [013.md](013.md) |
| 014 | Runtime launch argument validation | invalid paths and unsupported arguments fail before any process starts. | مكتمل حسب نطاقه | [014.md](014.md) |
| 015 | Process lifecycle model | start, running, stop-requested, stopped, and failed transitions are unit tested. | مكتمل حسب نطاقه | [015.md](015.md) |
| 016 | ADB discovery policy | only a user-selected local guest endpoint is queried; no network scan occurs. | مكتمل حسب نطاقه | [016.md](016.md) |
| 017 | Runtime diagnostic codes | startup failures map to stable codes with a human-readable next action. | مكتمل حسب نطاقه | [017.md](017.md) |
| 018 | Non-destructive runtime launch/stop spike | approved test guest starts and stops without altering boot settings. | مفتوح، تجهيزات موثقة | [018.md](018.md) |
| 019 | Baseline performance measurement method | cold boot, warm boot, idle CPU/RAM, and frame timing have repeatable definitions. | مكتمل حسب نطاقه | [019.md](019.md) |
| 020 | Runtime selection gate | decision names chosen runtime or records a blocking reason and defers integration. | مكتمل حسب نطاقه | [020.md](020.md) |

## 021–040 · دمج أندرويد فعليًا

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 021 | Implement the selected runtime adapter | adapter passes contract tests and has no placeholder success path. | مفتوح، تجهيزات موثقة | [021.md](021.md) |
| 022 | Runtime discovery | installed runtime version and path are detected without scanning unrelated folders. | مخطط | — |
| 023 | User-owned runtime registration | user can select a runtime and invalid binaries are rejected. | مخطط | — |
| 024 | Guest profile configuration | validated CPU, RAM, display, and storage settings survive app restart. | مخطط | — |
| 025 | Runtime process supervisor | exit code and standard logs are captured without leaving child processes behind. | مخطط | — |
| 026 | Local guest bridge setup | ADB is scoped to the selected instance and unreachable guests remain unpaired. | مخطط | — |
| 027 | First guest image setup | image source, digest, license, and storage use are confirmed before acquisition. | مخطط | — |
| 028 | First Android boot | guest reaches an observed Android-ready state on a documented host. | مخطط | — |
| 029 | Desktop guest window | guest can be focused, minimized, resized, and closed safely. | مخطط | — |
| 030 | Orientation and resolution control | supported profiles apply and unsupported values are refused. | مخطط | — |
| 031 | Guest graphics configuration | selected renderer is visible in diagnostics and fallback is explicit. | مخطط | — |
| 032 | Keyboard input bridge | text and navigation keys reach the guest in the tested layout. | مخطط | — |
| 033 | Mouse and pointer bridge | pointer, click, and scroll behavior is documented and tested. | مخطط | — |
| 034 | Authorized host-to-guest file transfer | only the selected files are copied and transfer results are reported. | مخطط | — |
| 035 | Guest persistence | installed app and user data remain after normal shutdown and restart. | مخطط | — |
| 036 | Guest snapshot and restore spike | a test snapshot restores to a verified state or reports unsupported. | مخطط | — |
| 037 | Clean guest shutdown | user data is flushed and process exit is confirmed. | مخطط | — |
| 038 | Crash recovery | a crashed guest is reported and no automatic destructive repair runs. | مخطط | — |
| 039 | Runtime update compatibility | upgrade preflight detects incompatible guest data and preserves a backup. | مخطط | — |
| 040 | Guest integration end-to-end check | provision, boot, input, install, persistence, and shutdown pass on a named host. | مخطط | — |

## 041–060 · التوافق ومثبّت التطبيقات

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 041 | APK metadata reader | package name, version, min SDK, target SDK, and ABI are reported for fixtures. | مخطط | — |
| 042 | APK signature inspection | valid signature is shown and malformed or unsigned packages are not marked trusted. | مخطط | — |
| 043 | ABI compatibility check | compatible, translated, and unsupported ABIs are distinguished. | مخطط | — |
| 044 | Minimum Android version check | incompatible packages are rejected before guest installation. | مخطط | — |
| 045 | APK install command wrapper | success requires a confirmed guest package result, not just process exit. | مخطط | — |
| 046 | APK uninstall and app inventory | package list matches the guest and unknown failures remain visible. | مخطط | — |
| 047 | Split APK set parser | required base and configuration splits are identified from fixtures. | مخطط | — |
| 048 | APKS archive reader | selected device configuration resolves to a complete compatible set. | مخطط | — |
| 049 | APKM archive reader | archive contents are validated before extraction or install. | مخطط | — |
| 050 | XAPK archive reader | APK and OBB files are classified without executing archive content. | مخطط | — |
| 051 | Split-set completeness validator | missing required splits produce a precise diagnostic. | مخطط | — |
| 052 | OBB discovery | expected package/version OBB files are identified without guessing download sources. | مخطط | — |
| 053 | OBB transfer | user-selected OBB lands in the correct guest location and is verified. | مخطط | — |
| 054 | Drag-and-drop install entry point | unsupported file types are rejected without starting an install. | مخطط | — |
| 055 | Batch install queue | each item has independent status, cancellation, and retry behavior. | مخطط | — |
| 056 | Duplicate and downgrade policy | existing version and signature differences are explained before replacement. | مخطط | — |
| 057 | Install dependency diagnostics | missing split, OBB, ABI, or API support is surfaced when detectable. | مخطط | — |
| 058 | Authorized source link workflow | official source and version/hash are shown and user consent precedes download. | مخطط | — |
| 059 | App manager UI | installed apps can be searched, launched, and uninstalled with confirmed results. | مخطط | — |
| 060 | Installer compatibility suite | valid, corrupt, incompatible, incomplete, and canceled fixtures all pass. | مخطط | — |

## 061–080 · الجرافيكس والأداء

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 061 | Renderer capability inventory | available renderers and unknown states are displayed accurately. | مخطط | — |
| 062 | Graphics settings model | unsupported renderer names are rejected by schema validation. | مخطط | — |
| 063 | Safe renderer selection | a failed renderer returns to the last known working choice. | مخطط | — |
| 064 | Frame-rate profile model | configured limit is enforced or clearly marked unsupported. | مخطط | — |
| 065 | Resolution profiles | each preset maps to actual guest dimensions and is reversible. | مخطط | — |
| 066 | Window resize performance check | resize events do not create runaway guest restarts. | مخطط | — |
| 067 | Frame-time telemetry | local measurement reports percentiles without uploading data. | مخطط | — |
| 068 | CPU allocation guard | guest cannot consume all host logical processors by default. | مخطط | — |
| 069 | RAM allocation guard | configuration cannot exceed safe available-memory thresholds. | مخطط | — |
| 070 | GPU acceleration test matrix | supported hardware, fallback, and known limitations are recorded. | مخطط | — |
| 071 | Graphics fallback flow | startup failure offers a safe fallback and preserves guest data. | مخطط | — |
| 072 | Video decode capability check | guest decode support is reported only after an actual test. | مخطط | — |
| 073 | Audio output path | guest audio can be muted and output device loss is recoverable. | مخطط | — |
| 074 | Fullscreen behavior | enter/exit fullscreen preserves resolution and keyboard focus. | مخطط | — |
| 075 | Multi-instance resource limits | launch is blocked with an actionable message when limits are exceeded. | مخطط | — |
| 076 | Gaming performance profile | profile changes only documented safe settings and can be reset. | مخطط | — |
| 077 | Thermal and power awareness | host power mode is observed without overriding user settings. | مخطط | — |
| 078 | Long-running performance soak | one-hour documented run has bounded memory growth or recorded blocker. | مخطط | — |
| 079 | Performance regression thresholds | baseline comparisons flag material regressions in CI or report. | مخطط | — |
| 080 | Graphics/performance review gate | advertised profiles have measured host and guest evidence. | مخطط | — |

## 081–100 · الواجهة والثيمات

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 081 | Desktop shell navigation | core screens are reachable by keyboard and pointer. | مخطط | — |
| 082 | Arabic and English localization base | language switching updates all shell strings in fixtures. | مخطط | — |
| 083 | Right-to-left layout support | Arabic screen order, alignment, and mixed text pass visual checks. | مخطط | — |
| 084 | Phone-sized guest frame | phone preset opens at documented dimensions and orientation. | مخطط | — |
| 085 | Tablet and desktop profiles | layouts adapt without clipped primary controls. | مخطط | — |
| 086 | Home screen integration plan | supported runtime launcher behavior and limits are documented. | مخطط | — |
| 087 | Lock-screen policy | host lock and guest lock behavior are distinct and tested. | مخطط | — |
| 088 | Notification bridge | notification access is opt-in and can be revoked. | مخطط | — |
| 089 | Quick settings access | guest quick settings can be opened and dismissed without hidden host shortcuts. | مخطط | — |
| 090 | Recent-apps navigation | guest recent-app action is reachable and testable. | مخطط | — |
| 091 | File manager entry point | guest and host file boundaries are shown clearly. | مخطط | — |
| 092 | Widget display feasibility | a supported widget renders or a documented runtime limitation is shown. | مخطط | — |
| 093 | Theme token system | colors, spacing, and typography load from a validated theme definition. | مخطط | — |
| 094 | Background and icon import | unsupported media is rejected and original files are not modified. | مخطط | — |
| 095 | Font selection | user-selected fonts render in Arabic and English or show a compatibility warning. | مخطط | — |
| 096 | Navigation style options | supported navigation modes persist and survive guest restart. | مخطط | — |
| 097 | Theme export | exported package includes only selected assets and a manifest. | مخطط | — |
| 098 | Theme import validation | malformed packages are rejected without partial application. | مخطط | — |
| 099 | Accessibility baseline | contrast, scaling, keyboard navigation, and labels pass documented checks. | مخطط | — |
| 100 | UI/theme release gate | visual regression report covers Arabic, English, phone, and desktop layouts. | مخطط | — |

## 101–120 · التخزين والأوضاع المحمولة

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 101 | Storage mode model | installed, portable, and full portable modes have validated distinct configuration values. | مخطط | — |
| 102 | User-selected data location | chosen path is writable and has space before any guest is created. | مخطط | — |
| 103 | Portable program layout | executable and guest data remain separable, with relative paths documented. | مخطط | — |
| 104 | Full portable layout | runtime, guest, apps, data, cache, and backups resolve on the chosen device. | مخطط | — |
| 105 | USB footprint measurement | measured install sizes are reported and no 4 GB promise is made. | مخطط | — |
| 106 | Storage quota warning | low free space warns before downloads, snapshots, or installs. | مخطط | — |
| 107 | Move guest data | copy, verify, switch, and rollback preserve the original until validation passes. | مخطط | — |
| 108 | Cache cleanup | only regenerable cache files are removed after user confirmation. | مخطط | — |
| 109 | Backup manifest | backup records guest version, app inventory, sizes, and checksums. | مخطط | — |
| 110 | Backup creation | consistent snapshot is produced or the app refuses unsafe live copying. | مخطط | — |
| 111 | Backup restore | restore validates version and digest before replacing data. | مخطط | — |
| 112 | Backup export/import | archive is portable across supported Windows machines and reports incompatibility. | مخطط | — |
| 113 | Portable drive removal | active guest blocks safe eject guidance until writes are flushed. | مخطط | — |
| 114 | Reconnect portable data | missing drive is detected and no new empty guest is silently created. | مخطط | — |
| 115 | Path and permissions checks | protected, network, and removable locations produce precise diagnostics. | مخطط | — |
| 116 | Data migration between modes | a verified migration preserves installed apps and settings. | مخطط | — |
| 117 | Storage encryption options review | encryption availability and key ownership are documented without hidden key storage. | مخطط | — |
| 118 | Data retention controls | user can inspect and delete guest data with a clear confirmation. | مخطط | — |
| 119 | Portable-mode recovery test | interrupted copy/restore recovers from a known checkpoint. | مخطط | — |
| 120 | Storage release gate | data retention, disk usage, migration, and safe-removal checks pass. | مخطط | — |

## 121–140 · ربط الموبايل

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 121 | Phone Link threat model | assets, trust boundaries, pairing, permissions, and abuse cases are documented. | مخطط | — |
| 122 | Pairing identity model | each phone has a distinct revocable identity and no shared default secret. | مخطط | — |
| 123 | Authenticated QR pairing | QR data is short-lived, one-time, and binds both endpoints. | مخطط | — |
| 124 | Session encryption design | key exchange and cipher choices are reviewed and no plaintext control path exists. | مخطط | — |
| 125 | Local-only transport discovery | same-LAN discovery does not contact external services or scan unrelated networks. | مخطط | — |
| 126 | USB transport spike | a user-selected phone connects over USB or a verified blocker is recorded. | مخطط | — |
| 127 | LAN without internet spike | pairing and file transfer pass with WAN access disabled. | مخطط | — |
| 128 | Device revocation | revoked identity cannot establish a new session and prior credentials are invalidated. | مخطط | — |
| 129 | Permission scopes | file, screen, input, clipboard, audio, notifications, and host control are separate scopes. | مخطط | — |
| 130 | Shared-folder authorization | only explicitly selected folders are accessible and scope can be revoked. | مخطط | — |
| 131 | Bidirectional file transfer | size, checksum, cancellation, overwrite, and partial-transfer behavior are tested. | مخطط | — |
| 132 | Android guest transfer | files move between paired phone, Windows, and guest with visible provenance. | مخطط | — |
| 133 | Screen mirroring spike | latency, quality, and supported-device limits are measured and reported. | مخطط | — |
| 134 | Guest control | input is limited to the guest unless Windows-control scope is separately enabled. | مخطط | — |
| 135 | Windows-control opt-in | off by default, explicit authorization, visible indicator, and immediate stop control. | مخطط | — |
| 136 | Clipboard opt-in | clipboard sync remains off until enabled and can be paused instantly. | مخطط | — |
| 137 | Audio and notifications opt-in | each feed has separate consent and revocation tests. | مخطط | — |
| 138 | Mobile gamepad mode | phone input reaches the guest only during an authorized active session. | مخطط | — |
| 139 | Remote internet access gate | remote access is off by default and requires explicit secure setup. | مخطط | — |
| 140 | Phone Link release gate | authentication, encryption, permission, revocation, and offline-LAN tests pass. | مخطط | — |

## 141–160 · الألعاب ووحدات التحكم

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 141 | Controller discovery | attached devices are identified without collecting unrelated device data. | مخطط | — |
| 142 | XInput input path | supported Xbox controller buttons and axes pass a fixture/device test. | مخطط | — |
| 143 | HID/DirectInput input path | supported generic controllers are mapped accurately or marked unsupported. | مخطط | — |
| 144 | PlayStation controller path | supported USB/Bluetooth model and limitations are documented. | مخطط | — |
| 145 | Bluetooth lifecycle | disconnect/reconnect does not leave stuck guest inputs. | مخطط | — |
| 146 | Native Android controller forwarding | guest receives controller events without touch overlay when supported. | مخطط | — |
| 147 | Touch-mapping eligibility check | mapping is disabled for apps or contexts where it is not allowed. | مخطط | — |
| 148 | Mapping canvas | controls can be placed, moved, selected, and removed with keyboard and pointer. | مخطط | — |
| 149 | Mapping control types | tap, hold, repeated action, and analog controls serialize correctly. | مخطط | — |
| 150 | Mapping geometry and scaling | controls stay aligned across supported resolutions and orientations. | مخطط | — |
| 151 | Mapping appearance settings | size and opacity persist per profile. | مخطط | — |
| 152 | Analog sensitivity and dead zone | values have safe ranges and match measured input response. | مخطط | — |
| 153 | Per-game profiles | profile selection follows the intended app package and handles missing profiles. | مخطط | — |
| 154 | Multiple profiles per game | users can name, select, duplicate, and delete profiles. | مخطط | — |
| 155 | Live mapping test | preview input is isolated from unrelated apps and can be canceled. | مخطط | — |
| 156 | Import/export mapping profiles | schema and version are checked; invalid files are rejected. | مخطط | — |
| 157 | Save & Play behavior | mapping marks are hidden by default while assigned controls still work. | مخطط | — |
| 158 | Keyboard/mouse profiles | bindings persist per game and do not intercept host shortcuts unexpectedly. | مخطط | — |
| 159 | Multi-controller sessions | each controller maps to the correct player or an explicit unsupported state. | مخطط | — |
| 160 | Gaming release gate | named-device tests, mapping persistence, and allowed-use review pass. | مخطط | — |

## 161–180 · الأمان والنسخ الاحتياطية والتحديثات ووضع Root

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 161 | Threat model refresh | runtime, installer, update, Phone Link, and data threats have owners and mitigations. | مخطط | — |
| 162 | Dependency inventory | every shipped dependency has a pinned version, source, and license record. | مخطط | — |
| 163 | Secret scanning | test fixtures and repository checks reject credentials and pairing secrets. | مخطط | — |
| 164 | Download verification | trusted digest/signature is checked before activation. | مخطط | — |
| 165 | Update channel manifest | channel, version, architecture, digest, and release notes are validated. | مخطط | — |
| 166 | Update authenticity | invalid or unsigned update metadata is refused without fallback bypass. | مخطط | — |
| 167 | Safe update staging | update is staged beside the current version and can roll back. | مخطط | — |
| 168 | Guest migration backup | incompatible guest update requires verified backup first. | مخطط | — |
| 169 | Security update status | Android patch level and runtime age are visible with source and date. | مخطط | — |
| 170 | Network exposure audit | listening sockets are enumerated and unnecessary exposure is blocked. | مخطط | — |
| 171 | Local API authentication | every privileged bridge request requires an authenticated session. | مخطط | — |
| 172 | File access audit | shared-folder access is scoped, logged locally, and revocable. | مخطط | — |
| 173 | Root feasibility review | supported runtime, data impact, security, and licensing are documented. | مخطط | — |
| 174 | Root switch state model | root is OFF by default and per-instance state survives restart. | مخطط | — |
| 175 | Root confirmation and restart | enable/disable requires confirmation and explains data/restart impact. | مخطط | — |
| 176 | Per-app root policy | app grants are explicit, reviewable, and revocable where runtime permits. | مخطط | — |
| 177 | Root audit view | supported privilege changes are visible; unsupported audit is labeled clearly. | مخطط | — |
| 178 | Integrity/anti-cheat guardrails | no bypass code, spoofing, or evasion guidance ships. | مخطط | — |
| 179 | Security and privacy review | high-risk findings are fixed or documented as release blockers. | مخطط | — |
| 180 | Security release gate | update, data, network, pairing, root, and secret checks pass. | مخطط | — |

## 181–200 · الاختبارات والاستقرار والإصدار

| Patch | الباتش في الخطة | شرط القبول من الخطة الأصلية | الحالة | السجل |
|---|---|---|---|---|
| 181 | Supported host matrix | each tested Windows build, CPU, GPU, and memory range has evidence. | مخطط | — |
| 182 | Clean install test | fresh Windows user can install and launch without undeclared prerequisites. | مخطط | — |
| 183 | Upgrade test | upgrade preserves settings and guest data or blocks with a clear backup path. | مخطط | — |
| 184 | Uninstall test | app files are removed while guest data follows the user's explicit retention choice. | مخطط | — |
| 185 | Localization regression suite | Arabic RTL and English layouts pass automated and visual checks. | مخطط | — |
| 186 | Installer corpus tests | valid, malformed, split, XAPK, OBB, and oversized fixtures are covered. | مخطط | — |
| 187 | Runtime compatibility suite | boot, ADB, input, network, persistence, and graphics run on named hosts. | مخطط | — |
| 188 | Phone Link security suite | unauthorized, revoked, expired, and replayed pairing attempts fail. | مخطط | — |
| 189 | Controller regression suite | button, axis, reconnect, mapping, and Save & Play checks pass. | مخطط | — |
| 190 | Storage corruption recovery | interrupted writes are detected and recovery does not destroy originals. | مخطط | — |
| 191 | Long-run stability suite | repeated boot/shutdown and overnight runs have bounded failures and recorded logs. | مخطط | — |
| 192 | Crash report privacy | local crash report is scrubbed and export requires user action. | مخطط | — |
| 193 | Accessibility review | keyboard, screen-reader labels, contrast, and scaling blockers are resolved. | مخطط | — |
| 194 | Performance release review | boot, idle, install, and frame-time results meet published thresholds. | مخطط | — |
| 195 | Release packaging | package includes required notices, checksums, and only licensed components. | مخطط | — |
| 196 | Release signing | signature verifies on a clean host and signing keys remain outside the repository. | مخطط | — |
| 197 | Release notes and known issues | every user-visible change and limitation is documented. | مخطط | — |
| 198 | Cross-device handover rehearsal | a clean checkout can identify current patch, tests, commit, and next task. | مخطط | — |
| 199 | Final security and compatibility audit | open blockers are reviewed and no unsupported claim remains. | مخطط | — |
| 200 | 1.0 release gate | all mandatory criteria pass, licensed artifacts are accounted for, and unresolved risks are explicit. | مخطط | — |

