#!/bin/bash

# IMPORTANT: ---------------------------------------------------------- #
# This script is executed on the CONTAINER machine after                #
# creating/recreating the Docker container                              #
# --------------------------------------------------------------------- #

source /opt/ros/$ROS_DISTRO/setup.bash

mkdir -p /home/ubuntu/ros_ws/src
sudo chown -R $(whoami) /home/ubuntu/

cd /home/ubuntu/ros_ws/

sudo rosdep init 2>/dev/null || true
rosdep update
sudo rosdep install --from-paths /home/ubuntu/ros_ws/src --rosdistro $ROS_DISTRO --ignore-src -y

parallel_workers=3
export CMAKE_BUILD_PARALLEL_LEVEL="$parallel_workers"
export MAKEFLAGS="-j$parallel_workers"
colcon build --parallel-workers "$parallel_workers" --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=Release
