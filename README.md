# Talon

**Multi-Agent Ground & Aerial Autonomy Simulator**

Talon is a deterministic robotics and drone autonomy simulator for designing, testing, and verifying navigation stacks across shared indoor and urban environments. It pairs differential-drive ground vehicles and 3D quadrotors with onboard LiDAR perception, 2.5D height-aware mapping, EKF state estimation, and selectable global/local planners, all inside an interactive 2D/3D engineering workbench.

> **Interactive Browser Demo:** Try the live workbench directly in your browser at **[ajeet-krish.github.io/Talon](https://ajeet-krish.github.io/Talon/)** (compiled from the exact same simulation kernel as the native desktop app and headless CLI).

![Talon 2D/3D Autonomy Workbench](docs/images/talon-workbench-hero.png)
*Screenshot placeholder: Capture the split 2D/3D desktop workbench showing a multi-agent or cluttered 3D mission with planned trajectories, LiDAR rays, and live telemetry panels (`docs/images/talon-workbench-hero.png`).*

---

## At a Glance

| Engineering Dimension | Specification / Result |
|---|---|
| **Vehicle Models** | Differential-drive UGV (`GroundDiffDrive`) & 3D Quadrotor UAV (`AerialQuadrotor`) |
| **Coordinate Frame & Units** | ENU Z-up (`+X` east, `+Y` north, `+Z` altitude), SI units (`m`, `m/s`, `rad`, `rad/s`) |
| **Control & Perception Loop** | Fixed timestep `dt = 0.05 s` (`20 Hz`) |
| **Global Planners** | `A*` (2D & 2.5D/3D), `Theta*` (any-angle smoothing), seeded `RRT*` |
| **Local Avoidance & Separation** | Dynamic Window Approach (`DWA`), `3D Reactive Avoidance`, `ORCA` multi-agent separation |
| **Perception & Estimation** | Onboard 2D/3D LiDAR raycasting, 2.5D occupancy grid, EKF with GPS-dropout dead-reckoning |
| **Benchmark Suite** | `7/7` scenarios passing with `0` collisions; `60/60` Monte Carlo runs (`10` seeds/scenario) |
| **Automated Verification** | `26/26` tests passing (kinematics, collision bounds, perception, EKF, CLI, UI state) |
| **Validation Status** | Simulation-verified (deterministic physics & analytical clearance bounds); not flight-tested |
| **Implementation** | Single-source [Blood](https://github.com/anomalyco/blood) (`0.0.24`) codebase (`1.9 MB` native app, `322 KB` web module) |

---

## Autonomy & Vehicle Capabilities

### 1. Vehicle Dynamics & Analytical Collision Geometry

- **Ground Differential-Drive UGV:** Models planar pose `(x, y, yaw)` and velocities `(vx, vy, omega_z)` subject to configurable linear speed (`2.0 m/s` default), angular rate (`2.5 rad/s`), and acceleration (`4.0 m/s^2`) limits, while tracking total control effort.
- **3D Quadrotor UAV:** Models full 3D pose `(x, y, z, yaw, pitch, roll)` with horizontal speed clamping (`3.0 m/s` default), climb/descent rate limits (`1.5` to `1.8 m/s`), acceleration-derived pitch/roll tilt, battery energy consumption (`Wh`), and toggleable 6-DOF wind disturbances (`wind_x`, `wind_y`).
- **Exact Signed-Distance Clearance:** Computes analytical clearance against room boundaries, boxes, cylinders, and 3D spherical keep-out zones. Ground rovers evaluate 2D footprints, while quadrotors evaluate full 3D clearance so they can climb over low barriers instead of taking wide lateral detours.

![3D Drone Overflight and Keep-Out Avoidance](docs/images/drone-3d-overflight.png)
*Screenshot placeholder: Capture the 3D viewport during `drone_overflight` or `drone_keepout_clutter`, highlighting vertical climb over a low barrier or routing around 3D spherical keep-out zones (`docs/images/drone-3d-overflight.png`).*

### 2. Onboard LiDAR Perception & Dynamic Replanning

- **Simulated LiDAR & 2.5D Occupancy Mapping:** Each vehicle casts `36` configurable rays up to `6.0` to `8.0 m` against true world geometry. Known static obstacles initialize the perceived map, while unmapped or relocated obstacles update cell heights (`cell_top_z`) dynamically upon detection.
- **Mid-Run Global Replanning:** When newly sensed obstacles block the active path, the replan manager triggers a fresh global solve from the vehicle's current pose, allowing safe recovery in unknown or changing environments.

![Onboard LiDAR Discovery and Mid-Run Replanning](docs/images/lidar-unknown-replan.png)
*Screenshot placeholder: Capture the 2D map with the perceived costmap overlay and LiDAR rays detecting an unmapped obstacle mid-run in `unknown_obstacle_replan` or `urban_dynamic_street` (`docs/images/lidar-unknown-replan.png`).*

### 3. Motion Planning & Multi-Agent Separation

- **Global Pathfinding:** Choose between grid-based `A*` (8-connected in 2D, 10-neighbor layered search in 3D with a `1.35x` vertical cost weight), `Theta*` any-angle line-of-sight smoothing for shorter, lower-effort paths, and seeded `RRT*` (`450` iterations, `18%` goal bias) for cluttered 3D spaces. Multi-waypoint missions chain obstacle-free legs sequentially.
- **Local Control & Reciprocal Avoidance:** Ground vehicles roll out velocity-turn arcs via `DWA` (`5 x 9` window); quadrotors combine 3D lookahead pursuit with LiDAR repulsive fields; mixed fleets use `ORCA` reciprocal velocity separation guarded by static-obstacle clearance checks.

### 4. State Estimation, Fault Injection & Interactive Workbench

- **EKF & Fault Resilience:** Includes an Extended Kalman Filter with GPS-dropout dead-reckoning, battery `Wh` energy budgets, and live fault injection (`GPS Dropout`, `LiDAR Dropout`, `Motor Degradation`, `Wind Gust`), alongside dynamic `Human`, `Car`, `NoFlyZone`, and `SpeedLimitZone` entities.
- **Interactive GNC Workbench:** Drag obstacles and waypoints directly on the 2D map with live path previews, resize geometry from corners, compare two global planners side-by-side (`A/B` overlay), inspect live `SPEED` and `CLEARANCE` strip charts, run 10-seed Monte Carlo sweeps in-app, and scrub through deterministic replay timelines.

![Telemetry Charts and A/B Planner Comparison](docs/images/telemetry-ab-compare.png)
*Screenshot placeholder: Capture the live `SPEED` and `CLEARANCE` strip charts alongside an A/B planner overlay (`A*` vs `Theta*` or `RRT*`) or active fault-injection controls (`docs/images/telemetry-ab-compare.png`).*

---

## Benchmark Scenarios & Quantitative Results

### Scenario Suite

| Scenario ID | Fleet | Room (`W x D x H` m) | Environment & Hazards | Autonomy Behavior Verified |
|---|---|---|---|---|
| `ground_empty_room` | 1 UGV | `20 x 16 x 6` | Open room | Baseline smooth differential-drive convergence |
| `ground_narrow_passage` | 1 UGV | `20 x 16 x 6` | 2 Boxes, 2 Cylinders | Tight `2.0 m` gap traversal with `0.20 m` inflation |
| `drone_overflight` | 1 UAV | `20 x 16 x 6` | 1 Low Box (`1.6 m`), 2 Tall Cylinders | Vertical climb and overflight vs. lateral detour |
| `drone_keepout_clutter` | 1 UAV | `22 x 16 x 6` | 2 KeepOutSpheres, 1 Cylinder, 1 Box | 3D keep-out sphere avoidance and altitude routing |
| `unknown_obstacle_replan` | 1 UGV | `20 x 16 x 6` | 1 Unmapped Box, 2 Cylinders | Mid-run LiDAR discovery triggering global replan |
| `multi_agent_mixed` | 2 UGVs + 1 UAV | `20 x 16 x 6` | 2 Cylinders | Crossing ground paths with aerial overflight (`ORCA`) |
| `urban_dynamic_street` | 1 UGV + 1 UAV | `22 x 16 x 6` | 1 Parked Car, 1 Patrolling Human, 1 SpeedLimitZone | Dynamic pedestrian avoidance and zone speed cap |

### Deterministic Single-Run Metrics (`dt = 0.05 s`)

| Scenario | Goals Reached | Time to Goal (s) | Path Length (m) | Min Clearance (m) | Collisions | Replans |
|---|---|---:|---:|---:|---:|---:|
| `ground_empty_room` (`Theta*` + `DWA`) | `true` | `9.75` | `18.33` | `1.65` | `0` | `0` |
| `ground_narrow_passage` (`A*` + `DWA`) | `true` | `10.45` | `19.67` | `0.23` | `0` | `0` |
| `drone_overflight` (`3D A*` + `Reactive3D`) | `true` | `5.85` | `15.72` | `0.33` | `0` | `0` |
| `drone_keepout_clutter` (`Theta*` + `Reactive3D`) | `true` | `6.90` | `20.10` | `0.42` | `0` | `1` |
| `unknown_obstacle_replan` (`Theta*` + `DWA`) | `true` | `8.90` | `16.60` | `0.71` | `0` | `7` |
| `multi_agent_mixed` (`Theta*` + `ORCA`) | `true` | `17.75` | `67.34` (sum) | `0.04` | `0` | `0` |
| `urban_dynamic_street` (`Theta*` + `ORCA`) | `true` | `11.30` | `33.37` (sum) | `0.35` | `0` | `0` |

### Global Planner A/B Tradeoff Comparison

Comparing `A*` against `Theta*` and `RRT*` demonstrates smoother trajectories, lower control effort, and higher clearance margins in 3D clutter:

| Scenario | Planner A | Planner B | Time A / B (s) | Path Len A / B (m) | Min Clear A / B (m) | Control Effort Delta (B - A) |
|---|---|---|---:|---:|---:|---:|
| `ground_narrow_passage` | `A*` | `Theta*` | `10.45` / `10.55` | `19.67` / `19.88` | `0.23` / `0.24` | `-0.54` |
| `ground_narrow_passage` | `A*` | `RRT*` | `10.45` / `10.70` | `19.67` / `20.24` | `0.23` / `0.25` | `-2.83` |
| `drone_keepout_clutter` | `A*` | `Theta*` | `6.95` / `6.90` | `20.36` / `20.10` | `0.32` / `0.42` | `-9.55` |
| `drone_keepout_clutter` | `A*` | `RRT*` | `6.95` / `6.95` | `20.36` / `20.23` | `0.32` / `0.53` | `-10.03` |

### Monte Carlo Batch Regression (`10` Seeds per Scenario)

| Scenario | Seeds | Pass Rate | Mean Time (s) | Worst Min Clearance (m) | Total Collisions |
|---|---:|---:|---:|---:|---:|
| `ground_empty_room` | `10` | `100%` | `9.75` | `1.65` | `0` |
| `ground_narrow_passage` | `10` | `100%` | `10.45` | `0.23` | `0` |
| `drone_overflight` | `10` | `100%` | `5.85` | `0.33` | `0` |
| `unknown_obstacle_replan` | `10` | `100%` | `8.90` | `0.71` | `0` |
| `multi_agent_mixed` | `10` | `100%` | `17.75` | `0.04` | `0` |
| `urban_dynamic_street` | `10` | `100%` | `11.30` | `0.35` | `0` |

> **Verification Scope:** All results are verified through deterministic simulation, analytical clearance bounds, speed/altitude property checks (`120` randomized trials), and `26` automated unit and scenario tests. They are not yet hardware-in-the-loop or flight-test validated.

---

## Quick Start

### Desktop Workbench & Test Suite

```sh
export PATH="$HOME/.blood/bin:$PATH"

# Verify build and run all 26 automated tests
blood check && blood test

# Launch the interactive 2D/3D desktop workbench
blood run
```

### Headless CLI (Batch Sweeps, A/B Comparisons & Telemetry Export)

```sh
blood run talon.main -- list
blood run talon.main -- run drone_overflight --csv flight.csv --json report.json
blood run talon.main -- batch ground_narrow_passage --seeds 10 --json batch.json
blood run talon.main -- compare drone_keepout_clutter --planner-a astar --planner-b thetastar
```

### Browser Build

```sh
sh scripts/build_web.sh
python3 -m http.server 8080 -d dist
```

---

## Project Layout

```text
src/
  core/          ENU coordinate math, world geometry, analytical 2D/3D collision, scenarios
  agents/        Differential-drive UGV and 3D quadrotor UAV dynamics (with 6-DOF wind & EKF)
  perception/    Onboard 2D/3D LiDAR raycasting and 2.5D perceived occupancy grid
  planners/      2D/3D A*, Theta*, seeded RRT*, DWA, 3D reactive avoidance, ORCA, replanning
  sim/           Fixed-timestep multi-agent simulation loop, replay recorder, metrics, A/B compare
  cli/           Headless runner, Monte Carlo batch sweeps, CSV/JSON telemetry export
  ui/            Native GPU 2D/3D desktop workbench, strip charts, fault & scenario controls
web/             Browser workbench and web export entrypoint
scenarios/       JSON definitions for the 7 built-in benchmark scenarios
```
