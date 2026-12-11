#!/usr/bin/env bash
# check_workstation.sh - prints what is installed, so you can describe your setup precisely.
ok()   { printf "  \033[32m%-22s\033[0m %s\n" "$1" "$2"; }
miss() { printf "  \033[33m%-22s\033[0m %s\n" "$1" "not found"; }
v() { local name=$1; shift; if out=$("$@" 2>/dev/null | head -1) && [ -n "$out" ]; then ok "$name" "$out"; else miss "$name"; fi; }

echo "== OS"
ok "Ubuntu" "$(. /etc/os-release && echo "$PRETTY_NAME")"
ok "Kernel" "$(uname -r)"
ok "CPU / RAM" "$(nproc) cores / $(free -h | awk '/Mem:/{print $2}')"
echo "== ROS 2 / simulation"
ok "ROS_DISTRO" "${ROS_DISTRO:-<not sourced>}"
v "ros2 cli"        bash -c 'ros2 --help >/dev/null && echo ok'
v "Gazebo (gz sim)" gz sim --versions
v "colcon"          bash -c 'colcon version-check 2>&1 | grep -m1 colcon-core'
for p in nav2_bringup slam_toolbox robot_localization ros_gz_sim explore_lite rf2o_laser_odometry px4_msgs micro_ros_agent; do
  if ros2 pkg prefix $p >/dev/null 2>&1; then ok "pkg $p" "$(ros2 pkg prefix $p)"; else miss "pkg $p"; fi
done
echo "== Drone"
v "PX4-Autopilot"   bash -c 'cd ~/PX4-Autopilot && git describe --tags'
v "MicroXRCEAgent"  bash -c 'command -v MicroXRCEAgent'
v "mosquitto"       bash -c 'mosquitto -h | head -1'
v "mavsdk (python)" python3 -c 'import mavsdk, importlib.metadata as m; print(m.version("mavsdk"))'
echo "== Embedded"
v "PlatformIO"      pio --version
echo "== FPGA"
v "Vivado"          bash -c 'vivado -version | head -1'
v "Icarus Verilog"  bash -c 'iverilog -V 2>&1 | head -1'
v "GTKWave"         bash -c 'gtkwave --version 2>&1 | head -1'
echo "== Editors / misc"
v "VS Code"         code --version
v "Docker"          docker --version
v "Python"          python3 --version
