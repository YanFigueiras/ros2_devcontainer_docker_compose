#!/bin/bash -e

# Ensure hostname resolves for services like vncserver
if ! grep -q "$HOSTNAME" /etc/hosts; then
    echo "127.0.1.1 $HOSTNAME" | sudo tee -a /etc/hosts >/dev/null
fi

source /opt/ros/$ROS_DISTRO/setup.bash
cd /home/ubuntu
exec "$@"
