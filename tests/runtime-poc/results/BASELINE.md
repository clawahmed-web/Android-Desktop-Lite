# Private runtime baseline worksheet

Use the [measurement protocol](../../../docs/decisions/runtime-performance-baseline.md). Start with all observations marked NOT RUN. Use PASS, FAIL, BLOCKED, NOT RUN, or UNSUPPORTED for each run.

- Test date and host/configuration label:
- Windows build, CPU, logical processors and RAM:
- GPU, graphics driver, power mode and power source:
- Runtime build, Android build, ABI, accelerator and renderer:
- Guest CPU/RAM, resolution, refresh or FPS cap:
- Readiness evidence for a new boot and timeout:
- Workload ID, workload settings and frame presentation boundary:
- Deviations, disturbances and unsupported metrics:
- Sanitized summary location:

| Boot mode | Attempt | Status | Successful duration (ms) | Evidence or reason |
|---|---|---|---|---|
| Cold | 1 | NOT RUN | | |
| Cold | 2 | NOT RUN | | |
| Cold | 3 | NOT RUN | | |
| Warm | 1 | NOT RUN | | |
| Warm | 2 | NOT RUN | | |
| Warm | 3 | NOT RUN | | |

| Measurement | Status | Evidence or summary |
|---|---|---|
| Idle CPU | NOT RUN | CPU delta, actual elapsed time, logical processor count and percent |
| Idle memory | NOT RUN | 60 samples, median and maximum observed working set in MiB |
| Frame timing | NOT RUN | Capture boundary, trace span and continuity, interval count, median and p95 in ms |

Keep raw traces private. Publish only numeric summaries and sanitized configuration and status information.
