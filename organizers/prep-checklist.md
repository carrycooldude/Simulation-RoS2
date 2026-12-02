# Organizer Preparation Checklist

A preconfigured board is recommended. Installing everything live is not suitable for a first-time audience.

## Hardware and room
- [ ] Participant kit per group: 1x VENTUNO Q and 1x power adapter. No monitor, keyboard, or mouse; everything is done headless over SSH.
- [ ] Spare USB-C data cables for the USB/ADB fallback, and adb (Android SDK Platform-Tools) on participant laptops.
- [ ] Windows laptop with admin rights, plus a spare.
- [ ] VENTUNO Q and laptop on the same LAN; verify peer-to-peer traffic is allowed.
- [ ] Projector and backup power/network cables.
- [ ] Share event IPs and SSH access privately; do not print a shared password.
- [ ] Assign each group a unique number from 1 to 101 (`<GROUP_ID>`). Participants use it as `ROS_DOMAIN_ID` and in `GZ_PARTITION=ventunoq_group<GROUP_ID>`. Never give two boards on the same LAN the same number.
- [ ] If several participants share one board, decide who runs ~/run_ventunoq_sim.sh. Only one simulation may run per board; everyone else uses only Terminal B commands.

## Participant ROS 2 install (guide Step 1)
- [ ] Merge the workshop branch to main before the event: participants download `Ubuntu/install_ros2_jazzy.sh` from main, and the GitHub Pages site deploys from main.
- [ ] Each board has finished App Lab first-time setup, has SSH enabled, and joins the venue Wi-Fi automatically.
- [ ] `curl` is on the board image (the guide pipes the installer from GitHub); `git` too, for the clone alternative.
- [ ] Run the script on a board image identical to the participants' and record how long it takes. It downloads ros-jazzy-desktop, which is large; many boards downloading at once can saturate venue internet. For more than a few boards, consider a local apt cache (for example apt-cacher-ng) or pre-installing ROS 2 so the script only verifies.
- [ ] Confirm the script ends with "installed and working" and that a second run is quick and makes no changes.
- [ ] Confirm the script's full apt upgrade does not break the prepared workshop workspace: after it, rebuild ~/ros2_ws and run the Gazebo steps. Use SKIP_UPGRADE=1 if the upgrade causes problems.
- [ ] Turtlesim works over SSH both ways: in the browser display (`http://<board-ip>:6080`, `DISPLAY=:99`) and with `QT_QPA_PLATFORM=offscreen`; `/turtle1/pose` changes after a Twist.
- [ ] The browser display service (`ros2-web-display`) starts after a reboot, and port 6080 is reachable from laptops on the venue network. It is an unauthenticated view of the virtual display, so use it only on the workshop LAN.

## Prepare the VENTUNO Q image
- [ ] Ubuntu 24.04 arm64 boots and SSH works.
- [ ] ROS 2 Jazzy sources from /opt/ros/jazzy/setup.bash.
- [ ] Workspace exists at ~/ros2_ws and install/setup.bash sources.
- [ ] Ubuntu/ros2_ws/src is copied into ~/ros2_ws/src and the ventunoq_workshop, edgeimpulse_ros, and arduino_router_ros packages build.
- [ ] Ubuntu APT dependencies are installed from Ubuntu/README.md; edge_impulse_linux and arduino-router-bridge Python SDKs are available to the ROS Python interpreter.
- [ ] If preparing a fresh board, the Arduino Router proxy image/build context is available; review the captured installer so it cannot overwrite the current classification controller.
- [ ] Gazebo Harmonic server and ROS-Gazebo bridge packages are installed.
- [ ] ~/run_ventunoq_sim.sh launches worlds/ventuno_q_diff_drive.sdf.
- [ ] World includes blue/green diff-drive vehicles, simulated camera, and training_obstacle.
- [ ] Edge Impulse ROS receives the simulated image topic and publishes /edgeimpulse_detector/classification.
- [ ] /ventunoq_classification_drive subscribes to /arduino/cmd_vel and classification; publishes /model/vehicle_blue/cmd_vel.
- [ ] Safety node requires fresh clear classification and fresh command; limits motion to 0.25 m/s and 0.80 rad/s; outputs zero when the gate closes.
- [ ] Cold boot, launch, clear/obstacle test, movement, and Ctrl+C shutdown all work.
- [ ] No stale duplicate Gazebo/controller processes remain.

## Fresh VENTUNO Q software setup (only when building a new board image)

Quickest path: run `Ubuntu/install_ros2_jazzy.sh`, the same one-command installer participants use in guide Step 1. It installs ROS 2, downloads the repository to `~/Simulation-RoS2`, and runs `Ubuntu/setup_workshop.sh` as its last stage. The manual steps below are the reference.
Participants use a prepared VENTUNO Q. Use this section only to build a fresh image. The supported target is Ubuntu 24.04 Noble arm64, ROS 2 Jazzy, Gazebo Harmonic. These are Ubuntu APT .deb package names; Debian itself is not validated for this workshop.

1. SSH to the board. Configure the official [ROS 2 Jazzy Ubuntu APT source](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) and [Gazebo Harmonic APT source](https://gazebosim.org/docs/harmonic/install_ubuntu/).
2. Install board packages:

~~~bash
sudo apt update
sudo apt install -y curl software-properties-common git ros-dev-tools ros-jazzy-ros-base ros-jazzy-ros-gz-bridge ros-jazzy-ros-gz-image ros-jazzy-vision-msgs ros-jazzy-diagnostic-msgs ros-jazzy-diagnostic-updater python3-colcon-common-extensions python3-opencv python3-numpy python3-requests python3-msgpack python3-watchdog python3-pyaudio python3-pip gz-sim8-cli gz-tools2 libgz-sim8-plugins libgz-physics7-dartsim libgz-physics7-bullet libgz-rendering8-ogre2
~~~

3. Install the Edge Impulse and Arduino Router Python SDKs:

~~~bash
python3 -m pip install --user --break-system-packages edge_impulse_linux arduino-router-bridge
~~~

The APT list supplies pyaudio as python3-pyaudio. If installing pyaudio with pip instead, install portaudio19-dev first. See [Ubuntu/README.md](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/README.md) for dependency roles, Debian support limits, and upstream package links.

4. Initialise rosdep (once per board; skip `rosdep init` if /etc/ros/rosdep/sources.list.d already exists), clone the repo, and build the ROS workspace:

~~~bash
sudo rosdep init
rosdep update
git clone https://github.com/carrycooldude/Simulation-RoS2.git ~/Simulation-RoS2
mkdir -p ~/ros2_ws/src
cp -a ~/Simulation-RoS2/Ubuntu/ros2_ws/src/. ~/ros2_ws/src/
source /opt/ros/jazzy/setup.bash
cd ~/ros2_ws
rosdep install --from-paths src --ignore-src -r -y --skip-keys ament_python
colcon build --symlink-install
source ~/ros2_ws/install/setup.bash
install -m 755 ~/Simulation-RoS2/Ubuntu/run_ventunoq_sim.sh ~/run_ventunoq_sim.sh
~~~

5. Stage the model. The .eim file is an executable and is stored in git without the executable bit, so set it explicitly. Pick the variant that loads with the installed Edge Impulse runtime:

~~~bash
mkdir -p ~/ros2_ws/models/edgeimpulse
install -m 755 ~/Simulation-RoS2/models/demo-ros2-ventunoq-simulation-linux-aarch64-v3-impulse.eim ~/ros2_ws/models/edgeimpulse/ventunoq_obstacle_cpu.eim
~~~

The launch file loads /home/arduino/ros2_ws/models/edgeimpulse/ventunoq_obstacle_cpu.eim by default; set VENTUNOQ_EI_MODEL to use another path. Confirm the detector log reports a successful model load.

The checked-in Ubuntu/setup_ventunoq_ros_gazebo.sh is the copy captured from the prepared board. It still generates an older detections-based controller, so it can overwrite the classification controller above; do not run it on a fresh board without reviewing it first. The archive also did not include the Docker build context for a new RouterBridge proxy image. A prepared VENTUNO Q with the existing proxy image/container is still required for the Arduino MCU exercise. Full details are in [Ubuntu/README.md](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/README.md).

## Edge Impulse model: offline participant path
Participants do not train a model or sign in to Studio during this workbook. The organizer must supply a working artifact or preloaded board.

Recommended model prep:
1. Sign in to Edge Impulse Studio using the organizer account.
2. Open the prepared Demo-RoS2-VentunoQ-Simulation project or create an image-classification project.
3. Collect examples from the same simulated camera viewpoint with training_obstacle both present and absent. Label them obstacle and clear. Keep train/test samples separated and include changes in lighting/position.
4. Configure image input to match the camera and selected model input. The observed project model reported 96x96 RGB.
5. Train, run model testing, inspect confusion between clear and obstacle, then improve data if results are weak.
6. In Deployment, choose Linux .eim, select an ARM64-compatible Linux build for the VENTUNO Q, and download the artifact.
7. Copy the file to the board, set the detector's model_path to its absolute path, and relaunch.
8. Test offline: disconnect internet, confirm model loads and classifications continue.

The exact export/runtime must match VENTUNO Q and Edge Impulse Linux SDK. A generic Linux .eim export does not prove NPU use. Edge Impulse documents full hardware acceleration for supported Linux targets, but the runtime and target must be verified on this board.

Two exported Linux ARM64 .eim variants are included under models/. Select the artifact compatible with the VENTUNO Q's installed Edge Impulse runtime, verify that the detector loads it, and record its SHA-256. Keep Studio credentials, API keys, and private data out of participant files.

## App Lab and Arduino RouterBridge
- [ ] App Lab connects to VENTUNO Q; Demo-RoS2 opens.
- [ ] Arduino_RouterBridge_ROS library is installed; board target is VENTUNO Q.
- [ ] Review sketch/sketch.ino and confirm /workshop/cmd_vel and its command timeout.
- [ ] Clean workshop copy has a reviewed Python entrypoint. The current tree includes a legacy vision_to_cmd_vel.py; it expects /edgeimpulse_detector/detections and must not be launched for this workbook.
- [ ] The workshop App (Simulation-RoS2) is on each board, or participants import `AppLab/Demo-RoS2.zip` (clean copy without the legacy script) as in guide Step 3.
- [ ] Tell participants to skip App Lab and board update prompts during the session.
- [ ] Run/upload the clean App Lab app; serial monitor says RouterBridge subscriber is ready.
- [ ] Router service and arduino_proxy start; proxy log reports /workshop/cmd_vel geometry_msgs/msg/Twist.
- [ ] Send a short /workshop/cmd_vel and observe onboard LED.
- [ ] Explain that the current sketch is an indicator, not Gazebo motor control.

Pin versions of the RouterBridge library, router ROS proxy, ROS, and App Lab. The Arduino library repository currently labels itself work in progress and lists VENTUNO Q as the supported board.

## Participant laptops
- [ ] Send participants the [laptop checklist](../docs/guide/before-you-begin.md#laptop-install-before-you-arrive) before the event: App Lab and the Gazebo Harmonic viewer must be installed in advance, on Windows, macOS, or Linux, following [Install the Gazebo viewer](../docs/guide/install-gazebo.md). No ROS 2 is needed on laptops.

## Prepare Windows Gazebo GUI (spare/demo laptops)
- [ ] Install Gazebo Harmonic in a single Pixi environment using the official Windows guide.
- [ ] Confirm GUI is Gazebo Sim 8.x and launches with gz sim -g.
- [ ] Keep Gazebo protobuf/plugins inside one Pixi environment to avoid descriptor mismatch.
- [ ] Verify required Qt setup and network discovery from the venue LAN.
- [ ] Test with actual event network. Guest Wi-Fi may block multicast/peer discovery.

## Freeze the workshop release
- [ ] Copy this folder to the workshop repository/zip.
- [ ] Add the actual .eim artifact only if redistribution is permitted.
- [ ] Record board image date, versions, checksums, IP placeholders, and model labels.
- [ ] Update VENTUNO_Q_IP, LAPTOP_IP, and GROUP_ID per venue.
- [ ] Copy the updated Ubuntu/run_ventunoq_sim.sh to ~/run_ventunoq_sim.sh on every board. It honours ROS_DOMAIN_ID/GZ_PARTITION from the shell and recreates the proxy container for that domain.
- [ ] Share the GitHub Pages link with participants, print the quick start, and keep the [troubleshooting page](../docs/troubleshooting.md) open for the facilitator.
- [ ] Run a cold-boot rehearsal without internet and without AI assistant access.