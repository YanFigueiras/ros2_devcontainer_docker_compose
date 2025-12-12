# ROS 2 Humble VS Code devcontainer with docker-compose for *development*
## _A simple way to run ROS 2 Humble for *DEVELOPMENT* using https://containers.dev/_

This repo contains a simple way to develop locally in a ROS 2 Humble docker container using the VS Code [devcontainers](https://containers.dev/). 
A  `development container` (or dev container for short) allows you to use a container as a full-featured development environment. It can be used to run an application, to separate tools, libraries, or runtimes needed for working with a codebase, and to aid in continuous integration and testing.

<details>
<summary> Details of the services in this container </summary>

- ROS 2 Humble with a base colcon workspace `/home/ubuntu/ros_ws/`;
- Support for arm64 (jetson orin nano) and amd64 architectures;
- Support for NVIDIA Docker runtime for linux hosts;
- VNC server that allows direct browser access (http://localhost:3080/), so nothing is required to install and use it;
- A `ssh` server, to allow direct access from outside (`ssh ubuntu@localhost -p 3022`);
- A web `vscode` server for easy remote access when deploying it on the robot (http://localhost:3081/);
- Automatic `xcode +` command executed on each attachment for local X forwarding;
- Preinstalled ROS 2 Humble stack with OpenVINS dependencies (rosbag2, Eigen, Boost, Ceres) and a ready-to-use OpenVINS workspace under `/opt/open_vins_ws`;
- MAVROS (plus GeographicLib datasets) and MAVProxy ready for PX4/ArduPilot integration out of the box;
- Custom environment and VScode configurations:
  - Open split terminals on launch;
  - Setup all environments variables automatically for running ROS 2;
  - Automatically open the VNC interface in a ROS tab;
  - Custom .vscode tasks to deploy ROS 2 demo nodes/RViz2;
  - Custom PS1 (terminal shell);
</details>

<div align="center">
  <img src="https://github.com/user-attachments/assets/6c085018-0b43-4f0e-9316-20bac5d0d4c1" alt="Fully loaded interface with the VNC client and multiple terminals on the bottom panel" style="text-align:center; width:70%">
  <br>
 Fully loaded interface with the VNC client and multiple terminals on the bottom panel.
</div>

## How to use?

### To develop locally, using `devcontainers` (local VScode)

<details>
<summary> Recommended for local development, with X11 sharing, etc.</summary>

- `git clone git@github.com:verlab/ros2_devcontainer_docker_compose.git`
- Verify the compose file used in `.devcontainer/devcontainer.json`, given your operating system:
  ```json
  "dockerComposeFile": [
        "../compose_linux_nogpu.yaml"
    ],
  ```
  - Use `../compose_linux_nvidia.yaml` when you have an NVIDIA GPU available on Linux.
  - Use `../compose_macos.yaml` if you use macOS.
- Open folder with VScode using the dev containers plugin (https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
  - `control + shift + p`
  - Write `Dev Containers: Reopen in Container` or  `Dev Containers: Rebuild and Reopen in Container`

<div align="center">
  <img src="https://github.com/user-attachments/assets/784b06f7-8225-4be8-a2b7-e6e96b8cc376" alt="Fully loaded interface with the VNC client and multiple terminals on the bottom panel" style="text-align:center; width:70%">
  <br>
 How to open the repo using the Dev Containers plugin in VScode.
</div>
</details>


### Headless run with `docker compose` (remote Jetson headless)

<details>
  <summary>Recommended for remote development, as for example, deploying a dev machine on the robot.</summary>
  
- `git clone git@github.com:verlab/ros2_devcontainer_docker_compose.git`
- `cd ros2_devcontainer_docker_compose`
- `BUILDKIT_PROGRESS=plain docker compose -f compose_jetson.yaml up --build`

`BUILDKIT_PROGRESS=plain` helps to visualize step by step output of each of the commands.
</details>

### Access to services

Once the container is up, then you can access the services via:

- VNC: http://localhost:3080
- VScode: http://localhost:3081
- SSH: `ssh ubuntu@localhost -p 3022`
  - user: `ubuntu`
  - pass: `ubuntu`

### USB camera bringup package

The workspace already ships with a ROS 2 package `usb_cam_bringup` that wraps the [`usb_cam`](https://github.com/ros-drivers/usb_cam) driver. After attaching to the container run:

```bash
cd ~/ros_ws
parallel_workers=3
export CMAKE_BUILD_PARALLEL_LEVEL="$parallel_workers"
export MAKEFLAGS="-j$parallel_workers"
colcon build --parallel-workers "$parallel_workers" --packages-select usb_cam_bringup
source install/setup.bash
ros2 launch usb_cam_bringup usb_cam.launch.py device:=/dev/video0 image_width:=1920 image_height:=1080
```

Override the `device`, `image_width`, `image_height`, `framerate`, or `pixel_format` launch arguments to match your camera.

### OpenVINS workspace

The container also includes a pre-built OpenVINS workspace in `/opt/open_vins_ws` that is sourced automatically. Launch any of the examples right away, e.g.:

```bash
ros2 launch ov_msckf subscribe.launch.py
```

If you want to hack on OpenVINS, clone it inside `~/ros_ws/src/` (or edit `/opt/open_vins_ws/src/open_vins`) and rebuild:

```bash
cd /opt/open_vins_ws
parallel_workers=3
export CMAKE_BUILD_PARALLEL_LEVEL="$parallel_workers"
export MAKEFLAGS="-j$parallel_workers"
colcon build --parallel-workers "$parallel_workers" --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=RelWithDebInfo
source install/setup.bash
```

### Tmux automations (OpenVINS + MAVROS)

The repository now ships a host-synced folder `local_tmux/` (mounted inside the container as `/home/ubuntu/tmux_shared`) with ready-to-use tmux/tmuxinator assets:

- `.tmux.conf`: shared tmux configuration with Dracula theme, pane labels, synchronize toggle on `y`, and a status button that triggers `/home/ubuntu/tmux_shared/scripts/shutdown_stack.sh` to stop ROS 2 launches and kill the tmux session.
- `session.yml`: a tmuxinator project that prepares ROS 2, `/opt/open_vins_ws`, and `~/ros_ws` overlays and opens four windows: Monitor (node list + htop), OpenVINS (launch + log follower), MAVROS (bridge + topic Hz), and Visualization (RViz 2 + topic watcher).
- `start.sh`: helper that symlinks the config, exports networking variables, picks a default MAVROS `FCU_URL` for `simulation` (`udp://:14550@127.0.0.1:14557`) or `hardware` (`serial:///dev/ttyUSB0:921600`), and boots the tmuxinator session (`$TMUX_SESSION_NAME`, default `openvins_stack`).

Usage (inside the container shell):

```bash
# Simulation stack (use FCU_URL env to override the MAVLink endpoint)
/home/ubuntu/tmux_shared/start.sh simulation

# Hardware stack
FCU_URL=serial:///dev/ttyACM0:921600 /home/ubuntu/tmux_shared/start.sh hardware
```

If a session with the same name is already active, the script simply attaches to it. Press the red "🛑 ENCERRAR TODOS" status button (or `prefix + x`) to stop the stack through `scripts/shutdown_stack.sh`.

### MAVROS ready (plus MAVProxy CLI)

The `/opt/open_vins_ws` workspace includes the MAVROS ros2 branch so it is ready once the container starts, and `local_mount/src` bundles a tiny `mavros_bringup` package with a configurable launch file. Use MAVProxy directly from the CLI (installed via pip) whenever you need a MAVLink console/map.

```bash
# MAVROS bridge with default parameters
ros2 launch mavros_bringup mavros_bridge.launch.py fcu_url:=udp://:14550@127.0.0.1:14557

# MAVProxy ground station (run from a terminal)
mavproxy.py --master=udp:127.0.0.1:14550 --console --map
```

Adjust the connection strings as needed for your FCU or simulator setup.
 
## Know issues

- The live preview opens a terminal with a message "cannot find shell for command XXXX". This can be safely ignored.
- The live preview will show a small box with a message "Please reopen the preview". This is fixed in the newest version of the live preview plugin.

## Links/References:

- https://www.youtube.com/watch?v=dihfA7Ol6Mw
- https://github.com/Tiryoh/docker-ros-desktop-vnc/
- https://github.com/atinfinity/nvidia-egl-desktop-ros2/
- https://www.reddit.com/r/ROS/comments/1gsoebe/dev_using_docker_containers/
- https://github.com/elkuno213/ros2-ws-template
- https://github.com/devrt/ros-devcontainer-vscode/

## License

MIT

**Free Software, Hell Yeah!**
# ros2_devcontainer_docker_compose
