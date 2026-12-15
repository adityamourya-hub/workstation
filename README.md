# Workstation

<!-- portfolio-context -->
**Research track — Verification.** Shared development and regression infrastructure for robotics and digital hardware. [Research index](https://github.com/adityamourya-hub).
<!-- /portfolio-context -->



![Overall workstation](docs/overall_workstation.png)

## Demo: the checks this workstation exists to run

`ci/run_ros_free_checks.sh` runs the ROS-free half of `ci/github-actions-ci.yml` (the pytest
and Verilog-simulation jobs) against the five project repos cloned side by side. This capture
is from a clean Ubuntu 24.04 machine on 2026-12-12. The `colcon-build` job needs ROS 2 Jazzy
and was not run here.

![ROS-free checks across all projects](docs/demo/ros_free_checks.png)

```bash
for r in exploration_amr lidar_imu_sensor gps_spoofing_detection microros-obstacle-rover fpga_dvs_event_processing; do
  git clone https://github.com/adityamourya-hub/$r
done
bash workstation/ci/run_ros_free_checks.sh
```

## The projects it supports

| Project | What its demo shows |
|---|---|
| [exploration_amr](https://github.com/adityamourya-hub/exploration_amr) | frontier exploration of the warehouse world until the completion monitor says done |
| [lidar_imu_sensor](https://github.com/adityamourya-hub/lidar_imu_sensor) | wheel slip bursts vs. an EKF that follows the gyro |
| [gps_spoofing_detection](https://github.com/adityamourya-hub/gps_spoofing_detection) | IMU dead reckoning catching jump / ramp / drag GPS attacks |
| [microros-obstacle-rover](https://github.com/adityamourya-hub/microros-obstacle-rover) | the avoidance state machine driving a closed-loop room |
| [fpga_dvs_event_processing](https://github.com/adityamourya-hub/fpga_dvs_event_processing) | Verilog BA filter, bit-exact vs. the Python model, with waveforms |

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

## 

| Path | What it is |
|---|---|
| `setup/install_ros2_jazzy.sh` | Official ROS 2 deb install (ros2-apt-source), Gazebo via ros_gz, everyday tools |
| `setup/check_workstation.sh` | Prints versions of everything — use it to describe your setup precisely |
| `setup/HUMBLE_NOTES.md` | Exact differences if the laptop runs Ubuntu 22.04 + Humble instead |
| `devcontainer/Dockerfile` + `devcontainer.json` | Reproducible ROS 2 Jazzy environment with all source-only dependencies prebuilt — VS Code "Reopen in Container" |
| `ci/github-actions-ci.yml` | CI: pytest for all projects, Verilog testbenches, colcon build + test |
| `vscode/extensions.json` | Recommended VS Code extensions (Python, C++, YAML, XML, PlatformIO, Verilog, Mermaid) |

#nit tests after any system update
