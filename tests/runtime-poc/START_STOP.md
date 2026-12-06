# Patch 018 live start and stop

Run this procedure on the intended Windows x64 host with a disposable Android guest approved by the user for local evaluation. Use the candidate review and private [results template](results/TEMPLATE.md). Keep all evidence on the test host and publish only sanitized summaries.

## Before launch

1. Record the exact backend build, guest image version and ABI, official source, verified provenance, and permitted evaluation use. Confirm that the user has accepted any applicable terms personally. Identify an isolated profile, writable guest storage, and one readiness source scoped to that profile.
2. Confirm the hardware and runtime prerequisites and the supported accelerator on the test host. Stop if the test requires a firmware or Windows boot configuration change.
3. Capture a read-only view of the Windows boot configuration before and after testing using the same command and permissions. Keep the output private. Compare both snapshots and record only the verdict. If either snapshot cannot be read, record UNKNOWN and leave that acceptance criterion open.
4. Define how the chosen adapter will identify and stop this instance. Revalidate its executable and configuration paths immediately before launch and pass separate arguments without a shell. Retain the process handle and record its start time. Identify any owned helper processes by their association with this launch. Never use image names or PID alone for cleanup, or terminate a shared service.
5. Record timeout values before starting. Use 180 seconds for readiness and 30 seconds for graceful shutdown as initial test settings. A different value can be set before the run and must be recorded along with the reason. Use a monotonic clock for deadlines.

## Run the scenarios

| Scenario | Procedure | Pass condition |
|---|---|---|
| Start and ready | Launch the isolated guest, record the launch time and check the documented readiness signal for this instance until the deadline. For a guest with ADB, use its explicitly selected local endpoint and confirm Android reports boot complete. | The launched guest reports ready before its deadline. A process or window alone is insufficient evidence. |
| Graceful stop | Request the runtime's documented shutdown for the same instance, then wait for its exit and verify owned helper exits. | The guest and owned helpers exit within the grace period. |
| Readiness timeout | Run the same disposable profile again with a test observer that withholds its ready signal. Use a short predeclared timeout, then request graceful stop and verify owned process exits. | The launcher reports a timeout, exits its wait loop, and cleans up the instance. Record that readiness was intentionally suppressed. |
| Cleanup and host comparison | Confirm the normal and timeout instances and their owned helpers are gone. Compare before/after boot configuration and verify unrelated runtime instances were unaffected. | The boot configuration is unchanged and neither test leaves owned processes running. |

If graceful shutdown reaches its deadline, record FAIL and identify the still-running instance. Use the runtime's documented cleanup only for this disposable instance and with verified ownership. If ownership is unclear, stop automated cleanup and record the remaining state for the user. A forced exit cannot pass graceful shutdown.

## Results

Record each scenario as PASS, FAIL, BLOCKED, or NOT RUN. Record durations, the readiness evidence type, and sanitized outcomes. Do not publish paths, raw boot configuration, identifiers, credentials, or guest artifacts. Complete Patch 018 only after every acceptance check passes on the intended Windows host. Use the same guest and readiness signal for Patch 019 performance measurements.
