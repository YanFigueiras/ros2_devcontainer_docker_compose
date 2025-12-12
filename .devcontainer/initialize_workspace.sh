#!/bin/bash
set -euo pipefail

source /opt/ros/$ROS_DISTRO/setup.bash

mkdir -p /home/ubuntu/ros_ws/src
cd /home/ubuntu/ros_ws

# Prime the colcon workspace with compile commands for IDE features
parallel_workers=3
export CMAKE_BUILD_PARALLEL_LEVEL="$parallel_workers"
export MAKEFLAGS="-j$parallel_workers"
colcon build --parallel-workers "$parallel_workers" --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
