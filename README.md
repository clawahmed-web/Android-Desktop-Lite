# Android Desktop Lite

A Windows x64 desktop host for a genuine Android guest runtime.

**Patch archive:** [project overview, all 200 patch entries, work log, and implementation commits](patches/README.md).

## Current status

Patches 001–017, 019, and 020 are complete. 19 of 200 patches are complete and 181 remain. [Patch 020's decision](docs/decisions/runtime-selection.md) defers runtime selection. Patch 021's shared adapter code requires a matching readiness or exit observation before its operation deadline. An optional [Android Emulator reference check](docs/decisions/android-emulator-reference-check.md) records installed package revisions without running them. The concrete provider depends on an approved guest and backend. Patch 019 defines a repeatable [runtime performance baseline](docs/decisions/runtime-performance-baseline.md) with a private worksheet and a tested summary calculator. Real measurements are pending the live guest test. Patch 018 is deferred and its runtime guest proof of concept is NOT RUN: no guest has been selected and approved, Android tools were not found in the current task execution environment, and virtualization state is unknown there. This environment check does not establish the state of the intended Windows host. No runtime was downloaded, installed, or launched, and no boot settings were changed.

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

The report is JSON. It does not download software, change Windows settings, enable virtualization, or send telemetry. Unknown virtualization fields have a field-specific limitation and a stable reason such as ACCESS_DENIED, QUERY_FAILED, NO_RESULT, or UNSUPPORTED; raw exception text is omitted. A null Android tool path means that executable was not found on the current process PATH.

To write a report to a chosen local file:

~~~powershell
pwsh -NoProfile -File tools/Get-HostCapabilities.ps1 -OutputPath .\host-capabilities.json
~~~

## Validate a saved report

~~~powershell
pwsh -NoProfile -File tools/Test-HostCapabilities.ps1 -ReportPath .\host-capabilities.json
~~~

The report follows docs/schemas/host-capabilities.schema.json. Unknown capability fields must be null and have a matching limitation beginning with the field path.

## Run checks

~~~powershell
pwsh -NoProfile -File tests/HostProbe.Tests.ps1
pwsh -NoProfile -File tests/HostCapabilitiesSchema.Tests.ps1
pwsh -NoProfile -File tests/HostBaseline.Tests.ps1
pwsh -NoProfile -File tests/RuntimeCandidateComparison.Tests.ps1
pwsh -NoProfile -File tests/RuntimeAdapter.Tests.ps1
pwsh -NoProfile -File tests/RuntimeManifest.Tests.ps1
pwsh -NoProfile -File tests/RuntimePocPlan.Tests.ps1
pwsh -NoProfile -File tests/LicenseInventory.Tests.ps1
pwsh -NoProfile -File tests/ArtifactHash.Tests.ps1
pwsh -NoProfile -File tests/SafeDiagnosticReport.Tests.ps1
pwsh -NoProfile -File tests/RuntimeAcquisition.Tests.ps1
pwsh -NoProfile -File tests/StorageLayout.Tests.ps1
pwsh -NoProfile -File tests/RuntimeArguments.Tests.ps1
pwsh -NoProfile -File tests/RuntimeLifecycle.Tests.ps1
pwsh -NoProfile -File tests/AdbDiscovery.Tests.ps1
pwsh -NoProfile -File tests/RuntimeDiagnostics.Tests.ps1
pwsh -NoProfile -File tools/Test-LicenseInventory.ps1
pwsh -NoProfile -File tools/Test-RuntimeManifest.ps1 -ManifestPath .\examples\runtime-manifest.example.json
~~~

## Verify a user-selected runtime artifact

Get the expected SHA-256 from the official source or another trusted channel. A matching hash proves the file matches that expected digest; it does not prove the source, license, or safety of the artifact.

~~~powershell
$expectedDigest = Read-Host 'Trusted 64-character SHA-256'
pwsh -NoProfile -File tools/Test-ArtifactHash.ps1 -Path .\runtime-image.iso -ExpectedSha256 $expectedDigest
~~~

The verifier reads locally and never downloads or modifies the artifact.

## Create a privacy-safe diagnostic report

The exporter keeps an explicit set of host fields, replaces Android tool paths with detected/not-detected flags, and reduces unknown details to field names. User names, credentials, APK contents, and full paths from other input fields are omitted. Output is written only to a local drive, and the input file cannot be overwritten.

~~~powershell
pwsh -NoProfile -File tools/New-SafeDiagnosticReport.ps1 -InputPath .\host-capabilities.json -OutputPath .\safe-diagnostic.json
~~~

The output contract is docs/schemas/safe-diagnostic-report.schema.json. Run its fixture and redaction checks with:

~~~powershell
pwsh -NoProfile -File tests/SafeDiagnosticReport.Tests.ps1
~~~

## Check the Windows host baseline

Run the checker directly to capture a read-only host report and return six PASS, FAIL, or UNKNOWN checks:

~~~
pwsh -NoProfile -File tools/Test-HostBaseline.ps1
~~~

Or assess a saved version 1 host report:

~~~
pwsh -NoProfile -File tools/Test-HostBaseline.ps1 -ReportPath .\host-capabilities.json
~~~

The checker uses Android Studio with Emulator minimums as a comparison reference. It does not set universal Android Desktop Lite requirements. It measures free space on the Windows system volume only; a future user-selected runtime volume can differ. An unrecognized CPU model, missing capability, or unmeasured system volume remains UNKNOWN. See docs/decisions/host-baseline.md for the source and classification rules.
## Safety and scope

This project does not promise compatibility with every Android app. It will not bypass Play Integrity, anti-cheat, or app security checks. Google services, proprietary runtime images, user APKs, and phone-pairing credentials must not be committed to this repository.
