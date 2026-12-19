# Workstation

<!-- portfolio-context -->
**Research track — Verification.** Shared development and regression infrastructure for robotics and digital hardware. [Research index](https://github.com/adityamourya-hub).
<!-- /portfolio-context -->

The shared base for five robotics projects: one install path for ROS 2 Jazzy and Gazebo, a reproducible dev container, recommended editor setup, and a CI pipeline that runs every project's tests. It applies normal DevOps practice (scripted setup, containers, CI, regression checks) to robotics, where "works on my machine" usually means a specific mix of OS, ROS distro, simulator and USB devices.

![Overall workstation](docs/overall_workstation.png)

**Contents:** [The projects](#the-projects-it-supports) · [How they fit together](#how-the-projects-fit-together) · [Demo](#demo-the-checks-this-workstation-exists-to-run) · [Machine](#machine-requirements) · [Install](#install-order) · [What's in this repo](#whats-in-this-repo) · [CI](#continuous-integration) · [How it's done in industry](#how-professionals-run-robotics-infrastructure) · [Roadmap](#known-issues-and-roadmap)

---

## The projects it supports

| Project | Robot | Robotics layer | What its demo shows | Tests |
|---|---|---|---|---|
| [exploration_amr](https://github.com/adityamourya-hub/exploration_amr) | Differential-drive AMR (sim) | SLAM, costmaps, planning, exploration | Frontier exploration of a warehouse until the completion monitor says done | 12 |
| [lidar_imu_sensor](https://github.com/adityamourya-hub/lidar_imu_sensor) | Same AMR (sim) | State estimation, EKF sensor fusion | Wheel-slip bursts vs an EKF that follows the gyro | 10 |
| [gps_spoofing_detection](https://github.com/adityamourya-hub/gps_spoofing_detection) | PX4 quadcopter (SITL) | Inertial navigation, integrity monitoring, telemetry | IMU dead reckoning catching jump / ramp / drag GPS attacks | 20 |
| [microros-obstacle-rover](https://github.com/adityamourya-hub/microros-obstacle-rover) | ESP32 rover (hardware) | Embedded control, micro-ROS, safety layers | The avoidance state machine driving a closed-loop room | 13 |
| [fpga_dvs_event_processing](https://github.com/adityamourya-hub/fpga_dvs_event_processing) | Event camera + FPGA | Perception front-end in digital logic | Verilog BA filter, bit-exact vs the Python model, with waveforms | 4 testbenches + 8 |

Test counts re-checked on 2026-12-19 by cloning each repo and running its suite.

## How the projects fit together

Together they cover the robotics stack from sensor wires to autonomy:

```mermaid
flowchart BT
  subgraph HW["Hardware & signals"]
    FPGA["fpga_dvs_event_processing<br/>sensor interface + filtering in logic"]
    ROVER["microros-obstacle-rover<br/>MCU I/O, motors, safety"]
  end
  subgraph EST["State estimation"]
    FUSION["lidar_imu_sensor<br/>EKF: wheels + IMU + LiDAR"]
    SPOOF["gps_spoofing_detection<br/>IMU vs GPS integrity"]
  end
  subgraph AUT["Autonomy"]
    EXPL["exploration_amr<br/>SLAM + Nav2 + exploration"]
  end
  WS["workstation<br/>install · devcontainer · CI"]
  FPGA --> FUSION
  ROVER --> FUSION
  FUSION --> EXPL
  SPOOF -. same idea - check one sensor against another .- FUSION
  WS --- HW
  WS --- EST
  WS --- AUT
```

| Handbook question | Answered by |
|---|---|
| How does the robot physically move? | rover (diff-drive kinematics, PWM), spoofing (quadcopter, PX4) |
| What can it measure? | FPGA (event camera), rover (ultrasonic, IMU), fusion (wheels, IMU, LiDAR) |
| What is its actual state? | fusion (EKF), spoofing (dead reckoning) |
| What exists around it? | exploration (SLAM, occupancy grid) |
| What should it do next? | exploration (frontiers, Nav2), rover (FSM) |
| Which commands produce that? | exploration (pure pursuit), rover (motor mixing) |
| Does it all run reliably? | rover (watchdog, reflex), spoofing (latched alarms), workstation (CI) |

---

## Demo: the checks this workstation exists to run

`ci/run_ros_free_checks.sh` runs the ROS-free half of `ci/github-actions-ci.yml` (the pytest and Verilog-simulation jobs) against the five project repos cloned side by side. Capture from a clean Ubuntu 24.04 machine on 2026-12-12. The `colcon-build` job needs ROS 2 Jazzy and was not run here.

![ROS-free checks across all projects](docs/demo/ros_free_checks.png)

```bash
mkdir robotics && cd robotics
git clone https://github.com/adityamourya-hub/workstation
for r in exploration_amr lidar_imu_sensor gps_spoofing_detection microros-obstacle-rover fpga_dvs_event_processing; do
  git clone https://github.com/adityamourya-hub/$r
done
pip install pytest numpy scipy matplotlib && sudo apt-get install -y iverilog
bash workstation/ci/run_ros_free_checks.sh
```

Every project keeps its core logic in plain Python modules with no ROS imports (`frontier_utils`, `drift_metrics`/`slip_model`, `dead_reckoning`, `avoidance_logic`, and the FPGA golden model). That is why most of the stack can be tested in seconds without ROS, Gazebo or hardware.

---

## Machine requirements

| Item | Recommendation | Why |
|---|---|---|
| OS | Ubuntu 24.04 LTS (native or dual boot) | ROS 2 Jazzy's Tier-1 platform. Gazebo and USB devices are painful in VMs |
| CPU / RAM | 8+ cores, 16 GB+ (32 GB for PX4 + Gazebo + Vivado together) | Gazebo, colcon and Vivado are all heavy |
| GPU | Any with working OpenGL (Intel iGPU is fine) | Gazebo `gpu_lidar` and RViz2 render with OpenGL |
| Disk | 100 GB+ free | PX4 toolchain, Vivado (~50+ GB), Docker images, bags |
| Ports | 2+ USB | ESP32 and Basys 3 at the same time |
| Everyday machine (optional) | Mac / Windows laptop | SSH or VS Code Remote-SSH into the Ubuntu box |

## Install order

```bash
bash setup/install_ros2_jazzy.sh      # ROS 2 Jazzy desktop, Gazebo Harmonic, colcon, rosdep, tmux, PlotJuggler
bash setup/check_workstation.sh       # what is installed (re-run any time)
```

Then each project adds its own stack with its own `scripts/install_deps.sh` (or `install_tools.sh`):

| Project | Adds |
|---|---|
| exploration_amr | Nav2, slam_toolbox, explore_lite (from source) |
| lidar_imu_sensor | robot_localization, rf2o (from source), rosbag2 MCAP |
| gps_spoofing_detection | PX4 SITL, XRCE agent, px4_msgs, MQTT, MAVSDK |
| microros-obstacle-rover | PlatformIO, micro-ROS agent |
| fpga_dvs_event_processing | iverilog, GTKWave, pyserial (+ Vivado notes; Vivado is a manual ~50 GB install) |

Running Ubuntu 22.04 + Humble instead? [`setup/HUMBLE_NOTES.md`](setup/HUMBLE_NOTES.md) lists every change (Gazebo plugin names, Nav2 parameter formats, rclc API, bag storage).

---

## What's in this repo

| Path | What it is |
|---|---|
| `setup/install_ros2_jazzy.sh` | Official ROS 2 deb install (ros2-apt-source), Gazebo via ros_gz, everyday tools |
| `setup/check_workstation.sh` | Prints versions of everything; use it to describe a setup precisely in bug reports |
| `setup/HUMBLE_NOTES.md` | Exact differences for Ubuntu 22.04 + Humble |
| `devcontainer/Dockerfile` + `devcontainer.json` | Reproducible ROS 2 Jazzy environment (`osrf/ros:jazzy-desktop-full` + Nav2, slam_toolbox, robot_localization, ros_gz, MQTT, iverilog) with source-only deps prebuilt: explore_lite, rf2o, px4_msgs, micro-ROS agent. VS Code "Reopen in Container" |
| `ci/github-actions-ci.yml` | CI template: pytest for all projects, Verilog testbenches, colcon build + test |
| `ci/run_ros_free_checks.sh` | Runs the ROS-free CI jobs locally against the five repos cloned side by side |
| `vscode/extensions.json` | Recommended VS Code extensions (Python, C++, YAML, XML, PlatformIO, Verilog, Mermaid) |

### Dev container

```bash
docker build -t robotics-ws -f devcontainer/Dockerfile .
xhost +local:docker                                   # allow GUI apps (RViz, Gazebo)
docker run -it --rm --net=host -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix -v $PWD/..:/work robotics-ws
```

`--net=host` lets DDS discovery and the micro-ROS / PX4 agents work without port mapping. For USB devices (ESP32, Basys 3) add `--device /dev/ttyUSB0` or run the agents on the host.

---

## Continuous integration

```mermaid
flowchart LR
  P["push / pull request"] --> U["unit-tests<br/>pytest, ROS-free cores<br/>(all 5 projects)"]
  P --> V["verilog-sim<br/>iverilog testbenches<br/>fail on any FAIL line"]
  P --> C["colcon-build<br/>osrf/ros:jazzy-desktop<br/>rosdep + build + colcon test"]
```

| Job | Runs | Container | Catches |
|---|---|---|---|
| `unit-tests` | pytest in every project | `ubuntu-24.04` | Logic regressions (frontiers, metrics, detector, FSM, golden model) |
| `verilog-sim` | `make sim` in the FPGA project | `ubuntu-24.04` + iverilog | RTL no longer matching the golden model |
| `colcon-build` | rosdep install, `colcon build`, `colcon test` | `osrf/ros:jazzy-desktop` | Broken packages, missing dependencies, launch/param syntax |

After any system update, re-run `bash setup/check_workstation.sh` and `bash ci/run_ros_free_checks.sh` before starting work.

---

## How professionals run robotics infrastructure

| Area | This repo | Production practice |
|---|---|---|
| **Environment** | Install script + one dev container | Versioned base images per robot/compute target, built in CI, also used on the robot; pinned apt snapshots |
| **Dependencies** | rosdep + source builds in the image | Internal apt/Debian mirrors, vendored source packages, `vcs` repos files with pinned commits |
| **CI** | Unit tests, RTL sim, colcon build | Same jobs plus simulation scenario tests (Gazebo/Isaac headless), linters (ament_lint, clang-tidy), coverage, and cross-compiled ARM builds |
| **Simulation testing** | Manual runs, offline Python sims | Hundreds of scenario runs per commit in the cloud, with pass/fail metrics (success rate, collisions, time to goal) |
| **Hardware testing** | Bench scripts | HIL rigs in CI: real MCUs/sensors driven by simulated inputs, and a fleet of test robots with automated nightly runs |
| **Data** | rosbags on disk | Central log storage, searchable by event, replayed for regression and for training data |
| **Deployment** | `colcon build` on the target | OTA updates of signed container images or Debian packages, staged rollouts, rollback |
| **Observability** | `ros2 topic hz`, tmux | Metrics and logs shipped to a backend (Prometheus/Grafana-style), alerting on robot health |

---

## Known issues and roadmap

**Known issues**

- `ci/github-actions-ci.yml` uses monorepo-style paths (`01_frontier_exploration_amr/…`, `05_fpga_dvs_event_processing`), but the projects now live in separate repositories. `ci/run_ros_free_checks.sh` already uses the split repo names. To use the YAML as is, check out the five repos into those folder names, or update the paths (see roadmap).
- The Dockerfile's header comment refers to an older `00_common_workstation/` path; use the build command above.
- The `colcon-build` job has not yet been run against the split repos.

**Roadmap**

1. Rewrite the CI workflow for the split repos: check out each project with `actions/checkout` (`repository:` + `path:`), or add a small per-repo workflow that reuses one shared action.
2. Publish the dev-container image to GHCR from CI so it isn't rebuilt locally.
3. Add a headless Gazebo smoke test (launch, wait for `/scan` and TF, exit) to the colcon job.
4. Add `ament_lint` / `ruff` / `verilator --lint-only` checks.
5. Arm64 build for Raspberry Pi / Jetson targets.

## Where to study

| Topic | Study |
|---|---|
| ROS 2 workspaces, colcon, packages | Handbook ch. 13; [ROS 2 Jazzy docs](https://docs.ros.org/en/jazzy/) |
| Docker, CI, reproducible builds for robotics | Handbook ch. 14 and 18 |
| Simulation tools (Gazebo, PX4 SITL) | Handbook ch. 15 |
