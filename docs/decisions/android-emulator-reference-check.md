# Android Emulator reference check on Windows

Use this offline check against an existing Android SDK install and one chosen Android Virtual Device (AVD) directory. This is preparation for testing the official Android Emulator as a candidate. The [runtime selection decision](runtime-selection.md) still requires provenance, permitted use, and evidence on the intended Windows host.

## Run the check

~~~powershell
pwsh -NoProfile -File tools/Test-AndroidEmulatorReference.ps1 -SdkRoot 'C:\path\to\Android\Sdk' -AvdDirectory 'C:\path\to\chosen-reference.avd'
~~~

Supply the already installed SDK root and the specific directory containing the chosen AVD's `config.ini`. The checker reads this file and the selected packages' `source.properties` files. It also checks for `emulator.exe`, `adb.exe`, and the selected `system.img` at the expected locations. It uses fixed paths under the two supplied directories. [Android Emulator directory layout](https://developer.android.com/studio/run/emulator-commandline) · [AVD selection and AOSP images](https://developer.android.com/studio/run/managing-avds) · [Package metadata fields](https://android.googlesource.com/platform/tools/base/+/refs/heads/main/sdklib/src/main/java/com/android/sdklib/repository/PkgProps.java) · [Emulator metadata example](https://android.googlesource.com/platform/external/qemu/+/emu-master-dev/source.properties)

The supported reference is a standard numeric Android API level with the AOSP `default` variant and `x86_64` ABI. Its image path must be relative to the specified SDK. The revision, API, variant, and ABI have to agree across the required metadata. Custom image locations, preview or Google service variants, alternate image search paths, ambiguous fields, network paths, and reparse point paths are outside the check's supported scope. Keep the paths under your control.

## Read the result

The tool emits a compact JSON report. Exit 0 and `REFERENCE_METADATA_COMPLETE` mean the expected files were present and the reported metadata agreed. Success supplies the emulator, platform tools, and system image revisions, image package ID, API level, and ABI. Exit 1 supplies a stable reason such as `SDK_NOT_FOUND`, `AVD_IMAGE_UNSUPPORTED`, or `SYSTEM_IMAGE_METADATA_INVALID`. Neither result includes directory paths or the AVD name.

Keep `liveGuestTest` at `NOT_RUN` in the evidence record. This check deals with file presence and declared version metadata. Treat binary authenticity, license review, acceleration, and actual Android readiness as separate evidence for the [live test procedure](../../tests/runtime-poc/START_STOP.md). The tool performs a read-only preflight for the reference candidate.
