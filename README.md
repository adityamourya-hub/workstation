# Robotics Workstation Setup

One Ubuntu laptop, five robotics projects. This repo is the shared foundation: the OS-level install, the dev environment, CI, and the tooling every project builds on. Each project repo then adds only what it needs on top.

![Overall workstation](docs/overall_workstation.png)

## The projects it supports

| Repo | What it is |
|---|---|
| [exploration_amr](https://github.com/adityamourya-hub/exploration_amr) | Autonomous frontier exploration & mapping (ROS 2 + Nav2 + Gazebo) |
| [lidar_imu_sensor](https://github.com/adityamourya-hub/lidar_imu_sensor) | LiDAR–IMU EKF sensor fusion, slip-robust odometry |
| [gps_spoofing_detection](https://github.com/adityamourya-hub/gps_spoofing_detection) | Drone telemetry + GPS-spoofing detection (PX4 SITL + MQTT) |
| [microros-obstacle-rover](https://github.com/adityamourya-hub/microros-obstacle-rover) | micro-ROS obstacle-avoiding rover on ESP32 |
| [fpga_dvs_event_processing](https://github.com/adityamourya-hub/fpga_dvs_event_processing) | DVS event-camera processing on Artix-7 FPGA |

## Machine requirements

| Item | Recommendation | Why |
|---|---|---|
| OS | Ubuntu 24.04 LTS (native, or dual boot) | ROS 2 Jazzy's Tier-1 platform. Gazebo and USB devices are painful in VMs |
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

Then each project adds its own stack via its own `scripts/install_deps.sh`:

- **exploration_amr** — Nav2, slam_toolbox, explore_lite (from source)
- **lidar_imu_sensor** — robot_localization, rf2o (from source), rosbag2 MCAP
- **gps_spoofing_detection** — PX4 SITL, XRCE agent, px4_msgs, MQTT, MAVSDK
- **microros-obstacle-rover** — PlatformIO, micro-ROS agent
- **fpga_dvs_event_processing** — iverilog, GTKWave, pyserial (+ Vivado notes; Vivado itself is a manual ~50 GB install)

## What's in this repo

| Path | What it is |
|---|---|
| `setup/install_ros2_jazzy.sh` | Official ROS 2 deb install (ros2-apt-source), Gazebo via ros_gz, everyday tools |
| `setup/check_workstation.sh` | Prints versions of everything — use it to describe your setup precisely |
| `setup/HUMBLE_NOTES.md` | Exact differences if the laptop runs Ubuntu 22.04 + Humble instead |
| `devcontainer/Dockerfile` + `devcontainer.json` | Reproducible ROS 2 Jazzy environment with all source-only dependencies prebuilt — VS Code "Reopen in Container" |
| `ci/github-actions-ci.yml` | CI: pytest for all projects, Verilog testbenches, colcon build + test |
| `vscode/extensions.json` | Recommended VS Code extensions (Python, C++, YAML, XML, PlatformIO, Verilog, Mermaid) |

## Daily habits that make this setup actually pleasant

- One tmux session per project (`scripts/start_workstation.sh` in each repo) so the layout is identical every run
- `source install/setup.bash` in every new terminal — the VS Code `ros2` terminal profile does this automatically
- Set `ROS_DOMAIN_ID` per project if two ROS systems ever share a network
- Record a rosbag of anything interesting — a bug you can replay is a bug you can fix
- Run `check_workstation.sh` and the unit tests after any system update
