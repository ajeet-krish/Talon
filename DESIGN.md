# Talon Industrial Robotics Workbench UI Specification

This document defines the visual architecture, design tokens, layout geometry, and interaction contracts for the Talon robotics and drone autonomy workbench.

## 1. Design Archetype

Talon follows a NASA Open MCT and Foxglove Studio industrial workbench aesthetic: matte charcoal and graphite docked panes, crisp `1px` hairline seams, zero empty gaps between panels, and a single restrained NASA-blue active signal. The interface prioritizes immediate engineering legibility and rapid mouse/keyboard operation over decorative dashboard styling.

### Explicit Exclusions

- No AI-style gradients, glowing neon cards, drop shadows, or glassmorphism.
- No rounded floating cards or outer viewport margins.
- No low-contrast gray-on-gray text; all primary and secondary labels meet WCAG AA contrast against their surface.
- No button sprawl; placement tools and overlays are grouped into compact dropdown menus that auto-revert to `Select / Drag`.

## 2. Zero-Gap Docked Pane Geometry

- Outer viewport padding: `0px`
- Gap between docked panels: `0px`
- Pane border-radius: `0px`
- Pane separation: `1px solid #262B35` hairline borders only
- Resizable splitters: The `1px` hairline border between docked panes serves as an invisible `5px` (`-2px` to `+2px`) resize hit-target that highlights to `#3B82F6` on hover or active drag.
- Viewport canvas clipping: 2D and 3D canvases clip strictly to their pane bounds (`overflow: hidden`) so geometry never bleeds into adjacent panels.

## 3. Color and Semantic Tokens

| Token | Hex | Role |
|---|---|---|
| `--bg-root` | `#111317` | Application root background |
| `--bg-panel` | `#16191F` | Top bar, left inspector, pane headers, bottom telemetry bar |
| `--bg-canvas` | `#0D0F13` | 2D Plan and 3D Perspective viewport canvases |
| `--bg-control` | `#1D2129` | Buttons, dropdown triggers, inputs, segmented control track |
| `--bg-control-hover` | `#252B36` | Subtle brightness lift on hover |
| `--border-hairline` | `#262B35` | `1px` panel seams, dividers, table rules |
| `--border-control` | `#353C4A` | Control outlines and active hover borders |
| `--text-primary` | `#E6E8EC` | Primary labels, headings, active values |
| `--text-secondary` | `#8B94A5` | Field labels, hints, inactive tab labels |
| `--text-muted` | `#5C6475` | Disabled states, subtle grid coordinates |
| `--accent-primary` | `#3B82F6` | Active tool, active view mode, primary CTA, active tab bar |
| `--accent-hover` | `#2563EB` | Hover state for primary accent controls |
| `--status-ok` | `#10B981` | Nominal status, actual executed trajectory |
| `--status-warn` | `#F59E0B` | Caution state, numbered waypoints, human/speed zones |
| `--status-fault` | `#EF4444` | Fault, collision, no-fly zone, destructive action |

## 4. Typography and Iconography

- UI Sans: `Inter`, `12px` Regular/Medium for labels and menu items; `10px` Semi Bold uppercase with `0.08em` letter-spacing for inspector section headers.
- Monospace Telemetry: `JetBrains Mono` (fallback `ui-monospace, SFMono-Regular, Menlo, monospace`), `11.5px` with `font-variant-numeric: tabular-nums` for all coordinates, speeds, timers, path lengths, clearances, and battery readouts.
- Iconography: Crisp `14px` outline icons (`1.5px` stroke weight, Lucide/Feather style) aligned with `12px` labels.

## 5. Control Craft

- Standard control height: `26px`
- Control border-radius: `2px`
- Default state: `#1D2129` fill with `1px solid #353C4A` hairline border and `#E6E8EC` text.
- Hover state: `#252B36` fill with `#4B5563` border (subtle brightness lift, zero glow or shadow).
- Active / selected state: `#3B82F6` solid fill with `#FFFFFF` text for primary toggles (`Select / Drag`, `Split`, `Play`), or a `2px` bottom `#3B82F6` indicator bar for inspector tabs (`Mission | Vehicle | Objects | Batch`).
- Grouped dropdowns: Compact triggers with a trailing chevron (`Scenario v`, `Add Entity v`, `Mission v`, `Overlays v`, `Camera v`). Every placement action (`Box`, `Cylinder`, `Keep-Out`, `Human`, `Car`, `+Waypoint`, `Set Start`, `Set Goal`) auto-reverts to `Select / Drag` immediately after placement.

## 6. Layout Architecture (`1440x900` Reference)

### 6.1 Top Command Bar (`36px` height, flush, `1px` bottom border)

- Left: `[TALON]` wordmark + `Scenario v` dropdown (7 built-in scenarios).
- Center: Transport cluster (`Play / Pause`, `Step`, `Reset`, `Speed v` from `0.5x` to `4.0x`).
- Right: Segmented View Toggle (`2D | 3D | Split`), `Batch (10x)` button, and `Undo` button (`Cmd/Ctrl+Z`).

### 6.2 Left Docked Inspector (`260px` default width, collapsible/resizable, `1px` right border)

- Flush 4-tab bar (`Mission | Vehicle | Objects | Batch`) with `2px` bottom `#3B82F6` indicator on the active tab.
- `EDIT TOOLS` group: `[Select / Drag]` primary toggle + `[Add Entity v]` dropdown (`Box`, `Cylinder`, `Keep-Out`, `Human`, `Car`) + `[Mission v]` dropdown (`+Waypoint`, `Set Start`, `Set Goal`).
- `Mission` tab: Compact active vehicle summary (`Rover` or `Drone`, max speed, active planner), numbered `WAYPOINTS` list with inline coordinate/altitude editing and delete action, and `OBSTACLES` list synchronized immediately with 2D canvas edits.
- `Vehicle` tab: Agent type switch (`Rover` / `Drone`), speed/omega/climb limits, planner selector (`A* | Theta* | RRT*`), and fault injection toggles.
- `Objects` tab: Selected entity inspector (pose, dimensions, height, obstacle kind, delete).
- `Batch` tab: 10-seed Monte Carlo runner and summary table.

### 6.3 Full-Bleed Center Viewports (`0px` gap, `1px` vertical splitter)

- Zero right panel so the 2D and 3D viewports receive maximum screen area.
- **2D Plan Viewport**: `26px` flush header (`2D PLAN: ENU Z-UP`, inline hint `Right-click grid, Drag, Del`, live tabular cursor coordinates `(x, y)m`, `Overlays v` dropdown for `Grid`, `LiDAR Rays`, `Costmap`, `Inflation Radius`, `EKF Covariance`). Canvas renders `#0D0F13` background, `#1B202A` meter grid, `#4B5563` room walls, obstacles, `S` and `G` markers, numbered amber waypoints, blue dashed planned path, and emerald actual path. Right-clicking the grid opens a contextual menu (`Edit Properties`, `Convert to Box`, `Convert to Keep-Out`, `Add Waypoint Here`, `Delete`). Pressing `Backspace` or `Delete` removes the selected item.
- **3D Perspective Viewport**: `26px` flush header (`3D VIEW`, `Camera v` preset dropdown: `Iso | Top | Chase | Reset`). Renders ENU Z-up wireframe room, floor grid, full 3D extruded cylinders, spheres, humans, cars, and 3D trajectories with non-cumulative orbit sensitivity.

### 6.4 Bottom Docked Telemetry and Timeline Strip (`48px` height, flush, `1px` top border)

- Left cluster: Compact metric cells separated by `1px` vertical hairlines (`TIME`, `STATUS`, `PATH`, `CLEARANCE`, `COLLISIONS`, `REPLANS`, `BATTERY`).
- Right cluster: Full-width precision scrub track with frame tick marks, `#3B82F6` progress fill, vertical playhead, and a `Charts ^` toggle for expanding live strip charts.
