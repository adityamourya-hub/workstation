# Reproducible ROS 2 Jazzy dev environment for projects 1-4 (the DevOps habit, applied to robotics).
#   docker build -t robotics-ws -f 00_common_workstation/devcontainer/Dockerfile .
#   docker run -it --rm --net=host -e DISPLAY=$DISPLAY -v /tmp/.X11-unix:/tmp/.X11-unix \
#       -v $PWD:/work robotics-ws
# (GUI apps need X11 forwarding: run `xhost +local:docker` on the host first.)
FROM osrf/ros:jazzy-desktop-full

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        ros-jazzy-navigation2 ros-jazzy-nav2-bringup ros-jazzy-slam-toolbox \
        ros-jazzy-robot-localization ros-jazzy-ros-gz ros-jazzy-rosbag2-storage-mcap \
        ros-jazzy-plotjuggler-ros ros-jazzy-tf2-tools ros-jazzy-xacro \
        python3-pip python3-pytest python3-scipy python3-matplotlib python3-paho-mqtt \
        mosquitto mosquitto-clients tmux git iverilog gtkwave \
    && rm -rf /var/lib/apt/lists/*

# source-only dependencies
WORKDIR /opt/deps_ws/src
RUN git clone --depth 1 https://github.com/robo-friends/m-explore-ros2.git \
 && git clone --depth 1 -b ros2 https://github.com/MAPIRlab/rf2o_laser_odometry.git \
 && git clone --depth 1 https://github.com/PX4/px4_msgs.git \
 && git clone --depth 1 -b jazzy https://github.com/micro-ROS/micro-ROS-Agent.git
WORKDIR /opt/deps_ws
RUN . /opt/ros/jazzy/setup.sh && rosdep update && \
    rosdep install --from-paths src --ignore-src -r -y && \
    colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release && rm -rf build log

RUN echo "source /opt/ros/jazzy/setup.bash" >> /root/.bashrc && \
    echo "source /opt/deps_ws/install/setup.bash" >> /root/.bashrc
WORKDIR /work
CMD ["bash"]
