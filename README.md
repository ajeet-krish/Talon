# Talon Autonomy Simulator

*Design, Planning, Perception, and Deterministic Verification of a Native-Blood Ground and Aerial Robotics Platform*

---

## 1. Abstract

Talon is a deterministic, multi-agent robotics and drone autonomy simulator written natively in [Blood](https://github.com/anomalyco/blood) (`0.0.23`). The platform unifies differential-drive ground vehicles and 3D quadrotors inside shared ENU Z-up indoor environments with analytical signed-distance collision checking, onboard 2D/3D LiDAR raycasting, 2.5D height-aware occupancy mapping, and a selectable global/local planning stack (`A*`, `3D A*`, `Theta*`, seeded `RRT*`, `DWA`, `3D Reactive Avoidance`, and `ORCA` multi-agent separation).

To eliminate the language-boundary drift common in multi-runtime robotics stacks, the entire simulation kernel, headless CLI, Monte Carlo regression runner, native GPU desktop workbench (`pkg/ui`), and WebAssembly browser target (`wasm32-unknown-unknown`) compile from a single Blood workspace with zero `unsafe` blocks and explicit typed effects (`needs` / `fails`). Across six benchmark scenarios spanning narrow-passage navigation, 3D barrier overflight, keep-out clutter, unknown-obstacle LiDAR replanning, and mixed-fleet crossing paths, every vehicle reaches its goal with zero collisions (`50/50` Monte Carlo batch passes across `10` seeds per scenario, `23/23` automated unit and property-based tests passing). All results are **solution-verified through deterministic simulation, analytical clearance bounds, and property-based testing; they are not yet hardware-in-the-loop or flight-test validated.**

| Headline Metric | Value |
|---|---|
| Implementation language | Blood `0.0.24` (zero `unsafe`, compile-time ownership, typed effects) |
| Native desktop + CLI binary | `1.9 MB` (`blood build talon.main --release`) |
| WebAssembly browser module | `322 KB` (`talon_web.wasm`, `wasm32-unknown-unknown`) |
| Coordinate frame and units | SI meters (`m`, `m/s`, `rad`, `rad/s`), ENU Z-up (`+X` east, `+Y` north, `+Z` up) |
| Fixed simulation timestep | `dt = 0.05 s` (`20 Hz` control and perception loop) |
| Vehicle models | Differential-drive UGV (`GroundDiffDrive`) and 3D Quadrotor UAV (`AerialQuadrotor`) |
| Global / local planners | `A*` (2D & 2.5D/3D), `Theta*`, seeded `RRT*`; `DWA`, `3D Reactive`, `ORCA` |
| Benchmark suite pass rate | `7/7` scenarios (`0` collisions); `60/60` Monte Carlo runs (`10` seeds each) |
| Automated verification | `26/26` tests passing (unit, scenario, EKF/battery, CLI, UI state, `verify.property`) |
| Validation status | Solution-verified in simulation; not experimentally flight-tested |

<p align="center"><em><strong>Table 1.</strong> Summary of system architecture, footprint, and verification metrics for Talon.</em></p>

---

## 2. Design Objectives and Iterative Evolution

Talon was architected around four core engineering goals:

1. **Single-source deterministic kernel:** Run the exact same pure simulation code in the headless CLI, Monte Carlo sweeps, native GPU desktop workbench, and browser WASM runtime with bit-for-bit repeatable trajectories.
2. **Unified ground and aerial autonomy:** Support both planar differential-drive rovers and 3D altitude-aware quadrotors in shared rooms containing boxes, cylinders, and 3D spherical keep-out zones.
3. **Authentic runtime replanning:** Pair global planning with simulated onboard LiDAR raycasting and a dynamic 2.5D perceived occupancy grid so unmapped or moved obstacles force genuine mid-run replans.
4. **Interactive engineering workflow:** Provide direct 2D map manipulation (live drag path preview, corner resizing, multi-waypoint authoring, undo/redo), an orbitable 3D perspective viewport, A/B planner comparison, and replay timeline scrubbing.

Across two major architectural generations, Talon transitioned from a multi-language prototype (`legacy-rust-web` branch) into a unified native Blood platform:

| Legacy Prototype (`legacy-rust-web`) | Native Blood Architecture (`main`) |
|---|---|
| Three-language stack: Rust `talon-core`, Python GNC/SIL harness, and TypeScript/React/R3F web UI bridged via PyO3 and `wasm-bindgen`. | Unified Blood `0.0.23` workspace (`talon` + `talon_web`) with zero FFI glue between kernel, CLI, and desktop UI. |
| Single-vehicle UAV focus in aerospace NED coordinates (`+Z` down) with static spherical keep-out avoidance. | Multi-agent UGV + UAV platform in ENU Z-up (`+Z` up) with 2D/3D collision, LiDAR perception, 2.5D/3D A*, Theta*, RRT*, DWA, and ORCA. |
| Separate web-only mission editor and replay viewer. | Dual-target workbench: native `pkg/ui` GPU desktop app (`1.9 MB`) and `wasm32` GitHub Pages bundle (`302 KB`). |

<p align="center"><em><strong>Table 2.</strong> Architectural evolution from the legacy multi-language prototype to the native Blood platform.</em></p>

---

## 3. System Architecture and Autonomy Stack

### 3.1 Pure Typed-Effect Kernel and Coordinate Frame

All world coordinates use SI meters in an **ENU Z-up** frame (`+X` right, `+Y` forward on the 2D plan, `+Z` altitude up). Pure simulation modules (`src/core/`, `src/agents/`, `src/perception/`, `src/planners/`, `src/sim/`) declare zero I/O capabilities (`needs`), isolating filesystem and windowing effects to the CLI (`src/cli/`) and desktop UI (`src/ui/`) entrypoints via `provide { std.sys.Host }` and `provide { ui.WindowHost }`.

### 3.2 Vehicle Dynamics and Collision Geometry

- **Ground Differential-Drive (`src/agents/ground.blood`):** Tracks `(x, y, yaw)` and `(vx, vy, omega_z)` under configurable `max_linear_speed` (`2.0 m/s` default), `max_angular_speed` (`2.5 rad/s`), and `max_accel` (`4.0 m/s^2`) bounds, accumulating control effort from linear and angular velocity deltas.
- **3D Quadrotor (`src/agents/drone.blood`):** Tracks 3D pose `(x, y, z, yaw, pitch, roll)` with horizontal speed clamping (`3.0 m/s` scenario default), vertical climb/descent rate limits (`1.5` to `1.8 m/s`), acceleration-derived pitch/roll tilt, and toggleable `HighFidelity6Dof` wind disturbance (`wind_x`, `wind_y`).
- **Analytical Signed-Distance Collision (`src/core/collision.blood`):** Computes exact signed clearance against room walls, floor, ceiling, axis-aligned `Box` obstacles, `Cylinder` columns, and 3D `KeepOutSphere` zones. Ground agents evaluate planar 2D footprints; aerial drones evaluate full 3D clearance so they can overfly low obstacles.

### 3.3 Onboard Perception and Planning Stack

- **LiDAR & 2.5D Perceived Grid (`src/perception/lidar.blood`):** At each step, `scan_lidar` sphere-traces `36` rays (configurable) up to `sensor_range` (`6.0` to `8.0 m`) against true room geometry. `PerceivedGrid` initializes from `known_at_start == true` obstacles and updates cell top heights (`cell_top_z`) dynamically when rays strike unmapped or relocated obstacles.
- **Global Planners (`src/planners/astar.blood`, `rrt_star.blood`, `replan.blood`):**
  - **2D / 3D Grid A\*:** 8-connected planar search for ground robots (with diagonal corner-cut prevention) and 10-neighbor `(ix, iy, iz)` layered search for drones with a `1.35x` vertical step cost weighting.
  - **Theta\* Smoothing:** Any-angle line-of-sight shortcutting (`smooth_path_theta`) over `PerceivedGrid` with `radius + inflation_radius` clearance.
  - **Seeded RRT\*:** Deterministic splitmix/xorshift PRNG sampling (`450` iterations, `18%` goal bias, `2.6 m` rewire radius) with Theta* post-smoothing.
  - **Multi-Waypoint Missions:** `plan_mission_path` chains consecutive obstacle-free legs `start -> wp[0] -> ... -> goal`.
- **Local Avoidance & Multi-Agent Separation (`src/planners/local.blood`):** Ground robots use Dynamic Window Approach (`DWA`) trajectory rollouts (`5 x 9` velocity-omega window); drones use 3D lookahead pursuit with LiDAR repulsive fields; multi-agent rooms apply `ORCA`-style reciprocal separation with a static-obstacle `dwa_arc_clearance` safety guard.

### 3.4 Dual-Target Workbench (`ui.app` Desktop and `wasm32` Web)

- **Native Desktop (`src/ui/app.blood`, `viewport_2d.blood`, `viewport_3d.blood`):** Dark slate GCS/CAD workbench built with Blood `pkg/ui` featuring a macOS-safe system bar, scenario & transport controls, `2D` / `3D` / `Split` viewports with strict `c.set_clip` boundaries, draggable panel splitters, direct on-map obstacle/waypoint drag & corner resize, live path preview during drag, `Cmd/Ctrl+Z` undo/redo, A/B planner overlay, live `SPEED` and `CLEARANCE` strip charts, and replay timeline scrubbing.
- **Browser Deployment (`web/main.blood`, `web/index.html`):** Compiles the exact Blood kernel (`SimWorld`, `plan_mission_path`, `run_monte_carlo`) to `talon_web.wasm` (`302 KB`) for static GitHub Pages hosting via `.github/workflows/deploy.yml`.

---

## 4. Benchmark Scenarios and Quantitative Verification

### 4.1 Scenario Suite Specification

| Scenario ID | Vehicle(s) | Room (`W x D x H` m) | Obstacles | Key Autonomy Behavior Tested |
|---|---|---|---|---|
| `ground_empty_room` | 1 UGV (`Theta*` + `DWA`) | `20 x 16 x 6` | `0` | Baseline smooth differential-drive convergence |
| `ground_narrow_passage` | 1 UGV (`A*` + `DWA`) | `20 x 16 x 6` | `2` Boxes, `2` Cylinders | Tight `2.0 m` central gap traversal with `0.20 m` inflation |
| `drone_overflight` | 1 UAV (`3D A*` + `Reactive3D`) | `20 x 16 x 6` | `1` Low Box (`1.6 m`), `2` Tall Cylinders | Vertical climb and overflight rather than lateral detour |
| `drone_keepout_clutter` | 1 UAV (`Theta*` + `Reactive3D`) | `22 x 16 x 6` | `2` KeepOutSpheres, `1` Cyl, `1` Box | 3D keep-out sphere avoidance and altitude navigation |
| `unknown_obstacle_replan` | 1 UGV (`Theta*` + `DWA`) | `20 x 16 x 6` | `1` Unknown Box, `2` Cylinders | Mid-run LiDAR discovery triggering global replan |
| `multi_agent_mixed` | 2 UGVs + 1 UAV (`Theta*` + `ORCA`) | `20 x 16 x 6` | `2` Cylinders | Crossing ground trajectories with aerial overflight |
| `urban_dynamic_street` | 1 UGV + 1 UAV (`Theta*` + `ORCA`) | `22 x 16 x 6` | `1` Car, `1` Patrolling Human, `1` SpeedLimitZone | Dynamic pedestrian avoidance, parked car, and zone speed cap |

<p align="center"><em><strong>Table 3.</strong> Built-in benchmark scenario specifications.</em></p>

### 4.2 Deterministic Single-Run Results

All six scenarios were executed via the headless CLI (`blood run talon.main -- run <id>`) at `dt = 0.05 s`:

| Scenario | Goals Reached | Time to Goal (s) | Path Length (m) | Min Clearance (m) | Collisions | Replans |
|---|---|---:|---:|---:|---:|---:|
| `ground_empty_room` | `true` | `9.75` | `18.33` | `1.65` | `0` | `0` |
| `ground_narrow_passage` | `true` | `10.45` | `19.67` | `0.23` | `0` | `0` |
| `drone_overflight` | `true` | `5.85` | `15.72` | `0.33` | `0` | `0` |
| `drone_keepout_clutter` | `true` | `6.90` | `20.10` | `0.42` | `0` | `1` |
| `unknown_obstacle_replan` | `true` | `8.90` | `16.60` | `0.71` | `0` | `7` |
| `multi_agent_mixed` | `true` | `17.75` | `67.34` (sum) | `0.04` | `0` | `0` |
| `urban_dynamic_street` | `true` | `11.30` | `33.37` (sum) | `0.35` | `0` | `0` |

<p align="center"><em><strong>Table 4.</strong> Measured deterministic run metrics across all six built-in scenarios.</em></p>

### 4.3 Global Planner A/B Tradeoff Comparison

Measured via `blood run talon.main -- compare <id> --planner-a ... --planner-b ...`:

| Scenario | Planner A | Planner B | Time A / B (s) | Path Len A / B (m) | Min Clear A / B (m) | Effort Delta (B - A) |
|---|---|---|---:|---:|---:|---:|
| `ground_narrow_passage` | `A*` | `Theta*` | `10.45` / `10.55` | `19.67` / `19.88` | `0.23` / `0.24` | `-0.54` |
| `ground_narrow_passage` | `A*` | `RRT*` | `10.45` / `10.70` | `19.67` / `20.24` | `0.23` / `0.25` | `-2.83` |
| `drone_keepout_clutter` | `A*` | `Theta*` | `6.95` / `6.90` | `20.36` / `20.10` | `0.32` / `0.42` | `-9.55` |
| `drone_keepout_clutter` | `A*` | `RRT*` | `6.95` / `6.95` | `20.36` / `20.23` | `0.32` / `0.53` | `-10.03` |

<p align="center"><em><strong>Table 5.</strong> A/B planner comparison showing reduced control effort and increased clearance for Theta* and RRT* in cluttered 3D environments.</em></p>

### 4.4 Monte Carlo Batch Regression (`10` Seeds per Scenario)

Measured via `blood run talon.main -- batch <id> --seeds 10`:

| Scenario | Seeds | Passed | Failed | Pass Rate | Mean Time (s) | Worst Min Clearance (m) | Total Collisions |
|---|---:|---:|---:|---:|---:|---:|---:|
| `ground_empty_room` | `10` | `10` | `0` | `100%` | `9.75` | `1.65` | `0` |
| `ground_narrow_passage` | `10` | `10` | `0` | `100%` | `10.45` | `0.23` | `0` |
| `drone_overflight` | `10` | `10` | `0` | `100%` | `5.85` | `0.33` | `0` |
| `unknown_obstacle_replan` | `10` | `10` | `0` | `100%` | `8.90` | `0.71` | `0` |
| `multi_agent_mixed` | `10` | `10` | `0` | `100%` | `17.75` | `0.04` | `0` |
| `urban_dynamic_street` | `10` | `10` | `0` | `100%` | `11.30` | `0.35` | `0` |

<p align="center"><em><strong>Table 6.</strong> Ten-seed Monte Carlo regression results (50 total simulation runs, 0 collisions).</em></p>

### 4.5 Property-Based Verification and Known Limitations

- **Property-Based Checks (`pkg/verify`):** `ground and drone speed bounds property` (`120` random command trials) verifies strict enforcement of `max_linear_speed`, `max_angular_speed`, `max_vertical_speed`, and room ceiling/floor bounds; `deterministic replay parity property` verifies identical final time, path length, collision count, and replan count across repeated runs.
- **Automated Suite:** `blood test` executes `26` tests across core math, analytical 2D/3D collision, LiDAR perception, EKF covariance & battery drain, JSON round-trip, all `7` scenarios, multi-waypoint drone flight, CSV/Monte Carlo/A-B CLI, and UI workbench state (`26 passed, 0 failed`).
- **Subsystem Extensions (Phase 4):** Includes EKF state estimation with GPS dropout dead-reckoning, battery Wh energy budgets, live fault injection (`GPS Dropout`, `LiDAR Dropout`, `Motor Degradation`, `Wind Gust`), `Human` / `Car` / `NoFlyZone` / `SpeedLimitZone` entities, 2D perceived costmap overlay, and an in-app 10-seed Monte Carlo runner.

---

## 5. Interactive Workbench, Web Deployment, and Headless CLI

### 5.1 Build, Check, and Test

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test
```

### 5.2 Native Desktop Workbench and Binary Build

```sh
# Launch native GPU desktop workbench (pkg/ui)
blood run

# Build standalone release binary (~1.9 MB)
blood build talon.main --release -o ./talon
./talon
```

### 5.3 WebAssembly Build and GitHub Pages Deployment

```sh
# Build dist/index.html and dist/talon_web.wasm (302 KB)
sh scripts/build_web.sh

# Preview locally
python3 -m http.server 8080 -d dist
```

Pushing to `main` triggers [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml), which installs Blood, runs `blood check && blood test`, builds `dist/`, and publishes to GitHub Pages.

### 5.4 Headless CLI and Telemetry Export

```sh
blood run talon.main -- list
blood run talon.main -- run drone_overflight --csv flight.csv --json report.json
blood run talon.main -- batch ground_narrow_passage --seeds 10 --json batch.json
blood run talon.main -- compare drone_keepout_clutter --planner-a astar --planner-b thetastar
blood run talon.main -- export-scenarios
```

---

## 6. Repository Layout

```text
package.blood                  Root Blood package manifest (talon)
workspace.blood                Workspace grouping talon (desktop/CLI) and web (talon_web)
package.lock                   Pinned Blood 0.0.23 dependency lockfile
src/
  main.blood                   Unified entrypoint (GUI default, CLI subcommands)
  core/                        Types, ENU math, analytical 2D/3D collision, 6 scenarios, tests
  agents/                      Differential-drive UGV and 3D quadrotor UAV models
  perception/                  Sphere-traced LiDAR raycasting and 2.5D perceived grid
  planners/                    2D/3D A*, Theta*, seeded RRT*, DWA, 3D reactive, ORCA, replan
  sim/                         Multi-agent SimWorld, replay frames, metrics, A/B compare, tests
  cli/                         Headless runner, Monte Carlo batch, CSV/JSON export, tests
  ui/                          Native pkg/ui workbench (2D/3D viewports, splitters, strip charts)
web/
  package.blood                WASM package manifest (talon_web)
  main.blood                   @export WASM API (list, plan_preview, simulate, batch)
  index.html                   Browser 2D/3D workbench backed by talon_web.wasm
scenarios/                     Exported JSON definitions for the 6 built-in scenarios
scripts/build_web.sh           Local wasm32 + static bundle build script
.github/workflows/deploy.yml   CI test + GitHub Pages deployment workflow
```
