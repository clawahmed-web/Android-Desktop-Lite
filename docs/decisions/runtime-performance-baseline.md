# Runtime performance baseline

Use this protocol after the [Patch 018 launch and stop test](../../tests/runtime-poc/START_STOP.md) passes on the Windows x64 test host. Run the measurements against the same approved guest. Record the results locally in [the baseline worksheet](../../tests/runtime-poc/results/BASELINE.md).

## Reproduce the environment

Record the Windows build, CPU and logical processor count, RAM, GPU and driver, power mode and whether the host is plugged in, exact runtime and Android build, accelerator, renderer, guest CPU/RAM, display resolution, and refresh or FPS cap. Keep these settings, the guest profile, display visibility, and background work consistent across runs. Record any departures. Take times from a host monotonic clock. State the readiness source used by the launch test.

## Define the measurements

| Measurement | Protocol |
|---|---|
| Cold boot | Start from a fully stopped guest with saved-state restore disabled. Keep the guest disk and host caches as they are. Measure from submitting the start request to the first Android-ready signal for that launch. Use three attempts with the same deadline. Allow the previous guest and its helpers to exit before the next attempt. |
| Warm boot | From a ready, running instance, issue the runtime's documented Android reboot while the runtime stays open. Measure from submitting the reboot request to the first verified ready signal for the new boot. Verify a new boot identifier or a documented reboot transition so a stale ready signal cannot end the timer. Use three attempts. Record unsupported when the runtime cannot reboot or expose a usable readiness signal. |
| Idle CPU | After the guest is ready, show its home screen with no user input and wait 30 seconds. Read the sum of cumulative user and kernel CPU time for the guest runtime and its known owned helpers at both ends of a 60-second window. CPU percent is 100 × summed CPU time delta ÷ (actual elapsed time × host logical processors). Treat the window as invalid if an owned process enters or leaves the group, or if counters are unavailable. |
| Idle memory | In the same window, record the sum of Windows working set for the same processes every second, starting one second after the opening CPU sample. Record 60 samples. Divide bytes by 1,048,576 to report MiB. Report median and maximum observed working set. This sum can count shared pages in more than one process. |
| Frame timing | Use a local, fixed workload in the guest that animates continuously and records its workload ID and settings. After a 10-second workload warm-up, collect consecutive presentation timestamps at one documented boundary such as the host compositor for the guest window. Capture a timestamp span of at least 30 seconds. Compute positive intervals between successive timestamps and report sample count, median, and nearest-rank 95th percentile in milliseconds. Discard captures with known event loss. Keep the measurement boundary and workload fixed for comparisons. A runtime without a usable presentation trace has an unsupported frame measurement. |

Record each attempt's status, duration for a successful boot, and any timeout or error. Keep deadline failures out of duration medians and retain their number in the worksheet. A boot median needs three successful attempts. Record whether any metric is incomplete and why. The calculator summarizes trace data supplied by the tester. The worksheet retains context, failures, and why a value is absent.

## Summarize a capture

Pass numeric arrays of successful boot durations, working-set samples, or presentation intervals. For idle CPU, pass the combined CPU time delta and observed elapsed time, both in milliseconds, and the logical processor count with the 60 memory samples. A valid idle elapsed time is 59 to 61 seconds. Boot and frame samples must be positive. Median uses the midpoint of the middle pair for an even sample count. The 95th percentile selects item ceiling(0.95 × count) in ascending order, counting from 1.

~~~powershell
./tools/Measure-RuntimeBaseline.ps1 -ColdBootMilliseconds $cold -WarmBootMilliseconds $warm -IdleCpuMilliseconds $cpuDelta -IdleElapsedMilliseconds $elapsed -LogicalProcessorCount $logicalProcessors -IdleWorkingSetMiB $idleMemory -FrameIntervalMilliseconds $frameIntervals
~~~

Provide only the metric groups for which evidence is available. Review summary numbers with the worksheet before publication. Keep raw traces, paths, credentials, and guest artifacts private. Synthetic fixtures verify the calculation. Real performance data stays pending until the approved guest is measured on the target host.
