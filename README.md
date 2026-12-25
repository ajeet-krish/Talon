# Talon Robotics and Drone Simulator

Talon is an industrial-grade robotics and drone simulation platform written natively in [Blood](https://github.com/anomalyco/blood). It combines a deterministic multi-agent simulation kernel, onboard perception and path planning, a headless batch/Monte Carlo CLI, and a native GPU desktop workbench (`pkg/ui`).

> The previous Rust, Python, and React/TypeScript prototype is preserved on the `legacy-rust-web` branch.

## Architecture

- **Pure Deterministic Kernel (`src/core/`, `src/agents/`, `src/perception/`, `src/planners/`, `src/sim/`):** Fixed-timestep simulation in SI meters (ENU Z-up) supporting both differential-drive ground robots and 3D quadrotors, tiered physics fidelity (fast deterministic dynamics and toggleable 6-DOF/EKF/wind/faults), onboard 2D/3D LiDAR raycasting, occupancy grid inflation, A*, Theta*, RRT*, DWA, 3D reactive avoidance, ORCA, record/replay, and A/B run comparison.
- **Headless CLI (`src/cli/`):** Runs single scenarios, parallel Monte Carlo batches, A/B comparisons, and CSV/JSON telemetry exports.
- **Native Desktop Workbench (`src/ui/`):** Dark industrial GCS/CAD interface built with Blood `pkg/ui` (`ui` and `ui.app`), featuring interactive 2D orthographic editing, an orbitable 3D viewport, split view, tabbed parameter inspectors, strip charts, and timeline scrubbing.

## Build and Test

```sh
blood check
blood test
blood run
```
