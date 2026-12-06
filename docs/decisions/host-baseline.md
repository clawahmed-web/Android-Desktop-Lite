# Windows host baseline decision

## Scope

The approved product specification requires Windows x64 as the first host target but does not approve numeric CPU, memory, or disk minimums for every possible Android runtime. Patch 007 therefore reports a clearly labeled Android Studio/Android Emulator comparison profile. Its outcome is diagnostic evidence, not a product compatibility promise or a runtime boot test.

## Reference values

The official Android Studio system requirements list 64-bit Windows 10, 16 GB RAM for Studio with Emulator, CPU virtualization enabled in firmware, a CPU microarchitecture after 2017 with examples of Intel 8th Generation Core i5 and AMD Ryzen 1000-series, and 16 GB free disk space. The Android Emulator guide also lists 16 GB RAM, 64-bit Windows 10 or higher, and 16 GB disk space for its best experience. These source values can change upstream:

- [Android Studio system requirements](https://developer.android.com/studio/install#system-requirements)
- [Run apps on the Android Emulator](https://developer.android.com/studio/run/emulator)

The checker interprets the listed 16 GB capacities as 16,000,000,000 bytes. This is a decimal GB comparison consistent with the published labels.

## Classification rules

- Windows build 10240 or higher with a Windows operating-system label passes the Windows 10+ check; older known builds fail. Missing build identity stays unknown.
- x64 passes the architecture check. A recognized x86 or ARM architecture fails because the product's first host target is x64. An unrecognized value stays unknown.
- Intel Core i5/i7/i9 generation 8 or newer, and recognized AMD Ryzen 5/7/9 series, pass the CPU reference check. A recognized older Intel Core generation fails. CPU model names outside the supported parser stay unknown instead of being guessed.
- Firmware virtualization true passes, false fails, and a missing state stays unknown. The checker does not change firmware or Windows features.
- Physical memory at or above 16,000,000,000 bytes passes; a lower known value fails; a missing value stays unknown.
- The optional systemVolumeFreeBytes value is measured from the Windows system volume. At or above 16,000,000,000 bytes passes; a lower known value fails; an absent or unavailable measurement stays unknown. It does not assert free space on another volume selected later for guest data.
- Overall status is FAIL if any check is known to fail; otherwise it is UNKNOWN if any check is unknown; only six passing checks produce PASS.

The optional disk field is backward-compatible with existing version 1 host reports. Old reports remain valid and yield an unknown disk result.

## Limits

This check does not prove that a specific runtime or Android guest can boot, accelerate graphics, install apps, or meet performance targets. GPU and display are not part of this profile. Runtime-specific requirements must be evaluated after a legally usable runtime is selected.
