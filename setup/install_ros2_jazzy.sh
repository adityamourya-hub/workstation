#!/usr/bin/env bash
# install_ros2_jazzy.sh - base robotics workstation: Ubuntu 24.04 + ROS 2 Jazzy + Gazebo Harmonic.
# Follows the official ROS 2 deb install (ros2-apt-source package). Run once on a fresh laptop.
#   bash 00_common_workstation/setup/install_ros2_jazzy.sh
set -euo pipefail

. /etc/os-release
if [ "${VERSION_CODENAME}" != "noble" ]; then
  echo "This script targets Ubuntu 24.04 (noble). You have ${PRETTY_NAME}."
  echo "On Ubuntu 22.04 install ROS 2 Humble instead (see HUMBLE_NOTES.md)."
  exit 1
fi

echo "== locale (UTF-8 required)"
sudo apt update && sudo apt install -y locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8

echo "== ROS 2 apt repository (ros2-apt-source)"
sudo apt install -y software-properties-common curl
sudo add-apt-repository -y universe
ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest \
  | grep -F "tag_name" | awk -F\" '{print $4}')
curl -L -o /tmp/ros2-apt-source.deb \
  "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb

echo "== ROS 2 Jazzy desktop (rclcpp/rclpy, RViz2, rqt, demos) + dev tools (colcon, rosdep, vcs)"
sudo apt update && sudo apt upgrade -y
sudo apt install -y ros-jazzy-desktop ros-dev-tools

echo "== Gazebo Harmonic via ros_gz (the Jazzy-paired Gazebo)"
sudo apt install -y ros-jazzy-ros-gz

echo "== everyday tools"
sudo apt install -y tmux git python3-pip python3-pytest python3-numpy python3-scipy python3-matplotlib \
  ros-jazzy-plotjuggler-ros ros-jazzy-rqt-tf-tree ros-jazzy-tf2-tools ros-jazzy-rosbag2-storage-mcap

echo "== rosdep"
sudo rosdep init 2>/dev/null || true
rosdep update

grep -q "/opt/ros/jazzy/setup.bash" ~/.bashrc || echo "source /opt/ros/jazzy/setup.bash" >> ~/.bashrc
echo
echo "Done. Open a new terminal, then check with:  bash 00_common_workstation/setup/check_workstation.sh"
