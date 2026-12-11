# 0. Common Workstation Setup

One Ubuntu laptop serves all five projects. Set it up once, then each project's `scripts/install_deps.sh` adds what that project needs.

![Overall workstation](docs/overall_workstation.png)

## Machine

| Item | Recommendation | Why |
|---|---|---|
| OS | Ubuntu 24.04 LTS (native, or dual boot) | ROS 2 Jazzy's Tier-1 platform. Gazebo and USB devices are painful in VMs |
| CPU / RAM | 8+ cores, 16 GB+ (32 GB for PX4 + Gazebo + Vivado together) | Gazebo, colcon and Vivado are all heavy |
| GPU | Any with working OpenGL (Intel iGPU is fine) | Gazebo `gpu_lidar` and RViz2 render with OpenGL |
| Disk | 100 GB+ free | PX4 toolchain, Vivado (~50+ GB), Docker images, bags |
| Ports | 2+ USB | ESP32 and Basys 3 at the same time |
| Everyday machine (optional) | Mac / Windows laptop | SSH or VS Code Remote-SSH into the Ubuntu box |

## Order of installation

```bash
bash setup/install_ros2_jazzy.sh                      # ROS 2 Jazzy desktop, Gazebo Harmonic, colcon, rosdep, tmux, PlotJuggler
bash setup/check_workstation.sh                       # what is installed (re-run any time)
bash ../01_frontier_exploration_amr/scripts/install_deps.sh     # Nav2, slam_toolbox, explore_lite
bash ../02_lidar_imu_sensor_fusion/scripts/install_deps.sh      # robot_localization, rf2o, rosbag2 MCAP
bash ../03_drone_gps_spoofing_detection/scripts/install_deps.sh # PX4, XRCE agent, px4_msgs, MQTT, MAVSDK
bash ../04_microros_obstacle_rover/scripts/install_deps.sh      # PlatformIO, micro-ROS agent
bash ../05_fpga_dvs_event_processing/scripts/install_tools.sh   # iverilog, GTKWave, pyserial (+ Vivado notes)
```

## What's in this folder

| Path | What it is |
|---|---|
| `setup/install_ros2_jazzy.sh` | Official ROS 2 deb install (ros2-apt-source), Gazebo via ros_gz, everyday tools |
| `setup/check_workstation.sh` | Prints versions of everything: use it to describe your setup precisely |
| `setup/HUMBLE_NOTES.md` | Exact differences if your laptop runs Ubuntu 22.04 + Humble |
| `devcontainer/Dockerfile` + `devcontainer.json` | Reproducible ROS 2 Jazzy environment with all source-only dependencies prebuilt (VS Code "Reopen in Container") |
| `ci/github-actions-ci.yml` | CI: pytest for all projects, Verilog testbenches, colcon build + test |
| `vscode/extensions.json` | Recommended VS Code extensions (Python, C++, YAML, XML, PlatformIO, Verilog, Mermaid) |

## Daily habits (worth saying in an interview)

- One terminal multiplexer session per project (`scripts/start_workstation.sh`), so the layout is the same every time.
- `source install/setup.bash` in every new terminal (the VS Code `ros2` terminal profile does this automatically).
- `ROS_DOMAIN_ID` set per project if two ROS systems share a network.
- Record a rosbag of anything interesting. A bug you can replay is a bug you can fix.
- Run `check_workstation.sh` and the unit tests after any system update.
