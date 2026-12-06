# Next patch

## Patch 002 — Reproducible runtime proof of concept

### Goal
Prepare an evidence-based, user-controlled test plan for the official Android Emulator reference path and open-source guest alternatives. Do not install software, download large images, accept SDK terms, enable Windows features, or change firmware settings automatically.

### Tasks
1. Specify prerequisites, exact versions, architecture, disk and memory needs.
2. Provide steps for a user to accept any Android SDK license personally, if they choose that candidate.
3. Record the exact source URL, image version, checksum, and license files for each open-source image.
4. Define observable tests for WHPX, boot readiness, ADB, graphics, keyboard/mouse, network, orientation, and persistent data.
5. Define a result template and explicit stop conditions for license, boot, performance, and security failures.

### Acceptance criteria
- A second engineer can follow the plan on a clean Windows x64 machine without guessing.
- No unsupported candidate is presented as the selected product runtime.
- No license is accepted by an agent and no image is downloaded by the plan itself.
- Test report separates PASS, FAIL, BLOCKED, and NOT RUN.

### Status
Not started. Do not begin until Patch 001 is verified on GitHub main.