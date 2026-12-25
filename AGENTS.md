# Talon Agent Guide

Talon is a native Blood (`0.0.22`) robotics and drone simulation platform.

## Blood Language Conventions

- Manifest: `package.blood` (`package.lock` pins verified dependencies).
- Source files: `.blood` under `src/`. Tests live in `*_tests.blood` or inline `test "..."` blocks.
- No `import` keyword: reference symbols by full module path (for example `std.text.trim`, `ui.View`, `ui.canvas.Ctx`).
- Typed effects: pure simulation kernel functions avoid I/O capabilities (`needs`), while CLI and UI entrypoints provide host capabilities via `provide { ... }`.
- Run `blood check` and `blood test` after every edit. Use `blood guide` and `blood guide std` for language and stdlib references.

## Architecture Boundaries

- `src/core/`: coordinate math, types, room/obstacle world, analytical 2D/3D collision, scenario schema.
- `src/agents/`: ground differential-drive and aerial quadrotor models (fast deterministic tier and high-fidelity 6-DOF/EKF tier).
- `src/perception/`: 2D/3D LiDAR raycasting and per-agent perceived occupancy grids with inflation.
- `src/planners/`: 2D and 2.5D/3D A*, Theta*, seeded RRT*, DWA, 3D reactive avoidance, ORCA, and replan manager.
- `src/sim/`: fixed-timestep multi-agent engine, deterministic recorder/replay, metrics, and A/B comparison.
- `src/cli/`: headless runner, Monte Carlo batch sweeps, CSV/JSON telemetry export, and regression reports.
- `src/ui/`: native GPU desktop workbench built with `pkg/ui` (`ui`, `ui.app`).
- `scenarios/`: built-in JSON scenario definitions.

## Coordinate Frame and Units

- Units: SI meters (`m`, `m/s`, `rad`, `rad/s`).
- World frame: ENU Z-up (`+X` right, `+Y` forward/up on 2D map, `+Z` altitude up).

## Style Rules

- Do not use em dashes, double hyphens used as dashes, or dash equivalents in code, comments, documentation, or commit messages.
