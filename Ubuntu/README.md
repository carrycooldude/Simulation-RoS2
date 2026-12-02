# VENTUNO Q Ubuntu ROS 2 workspace

This directory contains the Ubuntu-side files copied from the workshop VENTUNO Q. The VENTUNO Q runs the Gazebo server, simulated camera, ROS bridges, Edge Impulse detector, and gated rover controller. Start with the [participant guide](../docs/guide/before-you-begin.md).

## ROS package roles

| Package or library | Runs on | Workshop role |
|---|---|---|
| ventunoq_workshop | VENTUNO Q Linux / ROS 2 | Gazebo world, launch pipeline, and classification safety controller |
| [edgeimpulse_ros](https://github.com/edgeimpulse/edgeimpulse-ros) | VENTUNO Q Linux / ROS 2 | Runs an exported .eim model on images and publishes vision_msgs results |
| [arduino_router_ros](https://github.com/arduino/arduino_router_ros) | VENTUNO Q Linux / ROS 2 | arduino_proxy exposes Arduino Router RPC to ROS 2 topics and services |
| [Arduino_RouterBridge_ROS](https://github.com/arduino-libraries/Arduino_RouterBridge_ROS) | VENTUNO Q MCU sketch | Arduino library used by sketch code to receive RouterBridge messages |

The Edge Impulse ROS package's actual name is edgeimpulse_ros; this workspace does not contain a package named edgeimpulse_router_ros.

The active controller listens on /arduino/cmd_vel and /edgeimpulse_detector/classification, then publishes /model/vehicle_blue/cmd_vel. It forwards fresh, speed-limited commands only when the latest class is clear. The separate RouterBridge exercise sends /workshop/cmd_vel through the Linux proxy to the MCU LED; that path does not drive the simulated vehicle.

## Ubuntu 24.04 APT dependencies

Target: Ubuntu 24.04 Noble arm64 on VENTUNO Q, ROS 2 Jazzy, Gazebo Harmonic. Configure the official ROS 2 Jazzy APT source and OSRF Gazebo APT source first, following the [ROS 2 Jazzy Ubuntu deb guide](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) and [Gazebo Harmonic Ubuntu guide](https://gazebosim.org/docs/harmonic/install_ubuntu/). Jazzy debs are published for Ubuntu Noble amd64 and arm64. Gazebo ARM64 binaries are best-effort; this list matches the VENTUNO Q setup.

~~~
sudo apt update
sudo apt install -y curl software-properties-common git ros-dev-tools ros-jazzy-ros-base ros-jazzy-ros-gz-bridge ros-jazzy-ros-gz-image ros-jazzy-vision-msgs ros-jazzy-diagnostic-msgs ros-jazzy-diagnostic-updater python3-colcon-common-extensions python3-opencv python3-numpy python3-requests python3-msgpack python3-watchdog python3-pyaudio python3-pip gz-sim8-cli gz-tools2 libgz-sim8-plugins libgz-physics7-dartsim libgz-physics7-bullet libgz-rendering8-ogre2
~~~

These are APT .deb packages for Ubuntu. The ROS packages provide ROS core, message definitions, bridge nodes, and build tools. The Gazebo packages provide Sim 8 and the plugins used by this world. Use the Gazebo Harmonic metapackage instructions for other supported Ubuntu configurations instead of assuming the board-specific component list applies.

## Python SDK dependencies

The ROS APT packages do not install these SDKs. Install them into the same Python interpreter ROS uses:

~~~
python3 -m pip install --user --break-system-packages edge_impulse_linux arduino-router-bridge
~~~

The Edge Impulse node imports pyaudio at startup. This VENTUNO Q package list supplies it as python3-pyaudio. If you install pyaudio through pip instead, install portaudio19-dev and follow the [Edge Impulse ROS dependency instructions](https://github.com/edgeimpulse/edgeimpulse-ros/blob/main/README.md).

The Arduino proxy package manifest uses python3-msgpack, python3-watchdog, and python3-numpy from APT. Its Arduino bridge SDK is published as the pip package arduino-router-bridge; see [Arduino Router Bridge Python](https://github.com/arduino/arduino-router-bridge-py).

## Debian support

These ros-jazzy-* names and repository instructions target Ubuntu 24.04 Noble. Debian also uses .deb packages, but has different repositories and dependency builds; this workshop does not document a Debian install. Do not add Ubuntu's ROS repository to Debian. Use a ROS-supported Debian/source/container setup only after validating the VENTUNO Q and Gazebo compatibility.

## Included source

- install_ros2_jazzy.sh — one-command ROS 2 Jazzy install for VENTUNO Q, following Arduino's [Getting Started with ROS 2](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) tutorial (ALSA alignment, ROS repository, ros-jazzy-desktop, turtlesim, colcon, rosdep, ~/.bashrc, talker/listener self-test). It does not install the Gazebo and Edge Impulse workshop dependencies listed above.
- setup_workshop.sh — builds the workshop workspace from this repository on a board that is not preloaded: Gazebo source and packages, renderer shaders, Python SDKs, workspace build, model, launcher, and arduino-router group access. install_ros2_jazzy.sh runs it as its last stage (stage 11) when ~/ros2_ws is not preloaded; it can also be run on its own.
- run_ventunoq_sim.sh — board-side Gazebo/ROS launch wrapper. Runs the RouterBridge proxy in Docker when the prepared image exists, otherwise natively from the workspace.
- setup_ventunoq_ros_gazebo.sh — captured board provisioning script.
- ros2_ws/src/ventunoq_workshop/ — Gazebo world, launch file, classification safety controller, and dataset helpers.
- ros2_ws/src/edgeimpulse-ros/ — Edge Impulse ROS package source and upstream license.
- ros2_ws/src/arduino_router_ros/ — Arduino Router ROS proxy source and upstream license.

## Important before a clean-room setup

The provisioning script was copied from the working VENTUNO Q. It currently contains an older generated detections-based controller section; running it can overwrite the included classification-based package. Treat ros2_ws/src/ventunoq_workshop as authoritative and review/fix the provisioning script before using it on a fresh board.

The launch file expects a model at /home/arduino/ros2_ws/models/edgeimpulse/ventunoq_obstacle_cpu.eim by default. Set VENTUNOQ_EI_MODEL to another compatible .eim path if needed. The two Linux ARM64 model exports are in the repository models/ folder; confirm compatibility with the installed Edge Impulse runtime.

The run script expects Docker image ventunoq/arduino-router-ros-proxy:jazzy. If the image is missing, it tries to build from ~/ros2_ws/docker/arduino-router-proxy.Dockerfile. That Docker build context was not in the transferred archive, so a clean board still needs the proxy image prepared separately.

## Rebuild the ROS workspace from this checkout

On a VENTUNO Q with the APT and Python dependencies above installed, from a clone at ~/Simulation-RoS2:

~~~
cd ~/Simulation-RoS2
mkdir -p ~/ros2_ws/src
cp -a Ubuntu/ros2_ws/src/. ~/ros2_ws/src/
source /opt/ros/jazzy/setup.bash
sudo rosdep init   # first time on this board only
rosdep update
cd ~/ros2_ws
rosdep install --from-paths src --ignore-src -r -y --skip-keys ament_python
colcon build --symlink-install
source ~/ros2_ws/install/setup.bash
~~~

The board also needs a compatible model at the launch path above, installed with the executable bit (for example `install -m 755 models/<variant>.eim ~/ros2_ws/models/edgeimpulse/ventunoq_obstacle_cpu.eim`), and a prepared Arduino RouterBridge MCU sketch and proxy image before launch.

~~~
export ROS_DOMAIN_ID=<GROUP_ID>
export GZ_PARTITION=ventunoq_group<GROUP_ID>
~/run_ventunoq_sim.sh
~~~

If unset, the script falls back to ROS_DOMAIN_ID=0 and GZ_PARTITION=ventunoq_demo_ros2. With several boards on one LAN, give every board a different value.

For the laptop display, ROS checks, movement command, and obstacle-gating exercise, follow the [rover simulation guide](../docs/guide/simulation.md).