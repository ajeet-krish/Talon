# Talon Robotics and Drone Simulator

Talon is an industrial-grade robotics and drone simulation platform written natively in [Blood](https://github.com/anomalyco/blood). It combines a deterministic multi-agent simulation kernel, onboard perception and path planning, a headless batch and Monte Carlo CLI, and a native GPU desktop workbench (`pkg/ui`).

> The previous Rust, Python, and React/TypeScript prototype is preserved on the `legacy-rust-web` branch.

## Architecture

- **Pure Deterministic Kernel (`src/core/`, `src/agents/`, `src/perception/`, `src/planners/`, `src/sim/`):** Fixed-timestep simulation in SI meters (ENU Z-up) supporting both differential-drive ground robots and 3D quadrotors, tiered physics fidelity (fast deterministic dynamics and toggleable 6-DOF/wind), onboard 2D/3D LiDAR raycasting, 2.5D occupancy grid inflation, A*, Theta*, seeded RRT*, DWA, 3D reactive avoidance, ORCA multi-agent separation, deterministic replay, and A/B run comparison.
- **Headless CLI (`src/cli/`):** Runs single scenarios, Monte Carlo multi-seed batches, A/B planner comparisons, and CSV/JSON telemetry exports.
- **Native Desktop Workbench (`src/ui/`):** Dark industrial GCS/CAD interface built with Blood `pkg/ui` (`ui` and `ui.app`), featuring interactive 2D orthographic editing, an orbitable 3D perspective viewport, split 2D/3D mode, tabbed parameter inspectors, A/B path overlays, and timeline scrubbing.

## Build and Test

```sh
blood check
blood test
blood build talon.main -o ./talon
```

## Desktop Workbench and CLI Usage

```sh
# Launch native GPU desktop workbench
blood run

# List built-in scenarios
blood run -- list

# Run a scenario headlessly with CSV and JSON export
blood run -- run drone_overflight --csv flight.csv --json report.json

# Run a Monte Carlo batch sweep
blood run -- batch ground_empty_room --seeds 8 --json batch.json

# A/B compare global planners
blood run -- compare ground_narrow_passage --planner-a astar --planner-b thetastar
```
