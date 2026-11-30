# VENTUNO Q Ubuntu ROS 2 workspace

This directory contains the Ubuntu-side files copied from the workshop VENTUNO Q. The VQ runs the Gazebo server, simulated camera, ROS 2 bridges, Edge Impulse detector, and gated rover controller. Start at the repository root with [WORKSHOP.md](../WORKSHOP.md).

## Included

- `run_ventunoq_sim.sh` — board-side Gazebo/ROS launch wrapper.
- `setup_ventunoq_ros_gazebo.sh` — captured board provisioning script.
- `ros2_ws/src/ventunoq_workshop/` — Gazebo world, launch file, classification safety controller, and dataset helpers.
- `ros2_ws/src/edgeimpulse-ros/` — Edge Impulse ROS 2 package source and its upstream license.
- `ros2_ws/src/arduino_router_ros/` — Arduino RouterBridge ROS 2 proxy package source and its upstream license.

The active controller listens on `/workshop/cmd_vel` and `/edgeimpulse_detector/classification`, then publishes to `/model/vehicle_blue/cmd_vel`. It forwards fresh, speed-limited commands only while the current class is `clear`; it stops for obstacle, unknown, stale classification, or stale command.

## Important before a clean-room setup

The provisioning script is the copy captured from the working VQ. It currently contains an older generated detections-based controller section; running it can overwrite the included classification-based package. Treat the tracked package source in `ros2_ws/src/ventunoq_workshop` as authoritative, and review/fix the provisioning script before using it to create a fresh board image. The installed VQ used the classification controller included here.

The launch file expects an Edge Impulse model at `/home/arduino/ros2_ws/models/edgeimpulse/ventunoq_obstacle_cpu.eim` by default. Set `VENTUNOQ_EI_MODEL` to the actual model path when launching if you use another filename. The two Linux ARM64 model exports are in the repository's `models/` folder; confirm compatibility with the installed Edge Impulse Linux runtime before workshop day.

The run script expects a Docker image named `ventunoq/arduino-router-ros-proxy:jazzy`. If that image is absent, it tries to build from `~/ros2_ws/docker/arduino-router-proxy.Dockerfile`. That Docker build context was not present in the transferred archive, so the repo does not yet provide a from-zero proxy-container build. The original prepared VQ already had the image/container. See the root [README](../README.md) for this remaining setup limitation.

## Rebuild the ROS workspace from this checkout

On a VENTUNO Q with Ubuntu 24.04 arm64, ROS 2 Jazzy and the Gazebo Harmonic dependencies installed:

```bash
mkdir -p ~/ros2_ws/src
cp -a Ubuntu/ros2_ws/src/. ~/ros2_ws/src/
source /opt/ros/jazzy/setup.bash
cd ~/ros2_ws
rosdep install --from-paths src --ignore-src -r -y
colcon build --symlink-install
source ~/ros2_ws/install/setup.bash
```

If the checkout lives somewhere other than `~/Simulation-RoS2`, adjust the `cp` source path to the checkout's `Ubuntu/ros2_ws/src` directory. The board also needs the Edge Impulse Linux runtime and a compatible model file at the launch path above. For the Arduino proxy, install/prepare the RouterBridge MCU sketch and the proxy Docker image before launching.

Start on the VENTUNO Q:

```bash
export ROS_DOMAIN_ID=0
export GZ_PARTITION=ventunoq_demo_ros2
~/run_ventunoq_sim.sh
```

For the complete laptop display, ROS topic checks, short movement command, and obstacle-gating exercise, follow [WORKSHOP.md](../WORKSHOP.md).
