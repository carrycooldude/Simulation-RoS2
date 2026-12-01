# Organizer Preparation Checklist

A preconfigured board is recommended. Installing everything live is not suitable for a first-time audience.

## Hardware and room
- [ ] VENTUNO Q with approved supply, per group or a shared instructor board.
- [ ] Windows laptop with admin rights, plus a spare.
- [ ] VQ and laptop on the same LAN; verify peer-to-peer traffic is allowed.
- [ ] Projector and backup power/network cables.
- [ ] Share event IPs and SSH access privately; do not print a shared password.
- [ ] Assign each group a unique number from 1 to 101 (<GROUP_ID>). Participants use it as ROS_DOMAIN_ID and in GZ_PARTITION=ventunoq_group<GROUP_ID>. Never give two boards on the same LAN the same number.
- [ ] If several participants share one board, decide who runs ~/run_ventunoq_sim.sh. Only one simulation may run per board; everyone else uses only Terminal B commands.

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

## Edge Impulse model: offline participant path
Participants do not train a model or sign in to Studio during this workbook. The organizer must supply a working artifact or preloaded board.

Recommended model prep:
1. Sign in to Edge Impulse Studio using the organizer account.
2. Open the prepared Demo-RoS2-VentunoQ-Simulation project or create an image-classification project.
3. Collect examples from the same simulated camera viewpoint with training_obstacle both present and absent. Label them obstacle and clear. Keep train/test samples separated and include changes in lighting/position.
4. Configure image input to match the camera and selected model input. The observed project model reported 96x96 RGB.
5. Train, run model testing, inspect confusion between clear and obstacle, then improve data if results are weak.
6. In Deployment, choose Linux .eim, select an ARM64-compatible Linux build for the VQ, and download the artifact.
7. Copy the file to the board, set the detector's model_path to its absolute path, and relaunch.
8. Test offline: disconnect internet, confirm model loads and classifications continue.

The exact export/runtime must match VQ and Edge Impulse Linux SDK. A generic Linux .eim export does not prove NPU use. Edge Impulse documents full hardware acceleration for supported Linux targets, but the runtime and target must be verified on this board.

Two exported Linux ARM64 .eim variants are included under models/. Select the artifact compatible with the VENTUNO Q's installed Edge Impulse runtime, verify that the detector loads it, and record its SHA-256. Keep Studio credentials, API keys, and private data out of participant files.

## App Lab and Arduino RouterBridge
- [ ] App Lab connects to VENTUNO Q; Demo-RoS2 opens.
- [ ] Arduino_RouterBridge_ROS library is installed; board target is VENTUNO Q.
- [ ] Review sketch/sketch.ino and confirm /workshop/cmd_vel and its command timeout.
- [ ] Clean workshop copy has a reviewed Python entrypoint. The current tree includes a legacy vision_to_cmd_vel.py; it expects /edgeimpulse_detector/detections and must not be launched for this workbook.
- [ ] Run/upload the clean App Lab app; serial monitor says RouterBridge subscriber is ready.
- [ ] Router service and arduino_proxy start; proxy log reports /workshop/cmd_vel geometry_msgs/msg/Twist.
- [ ] Send a short /workshop/cmd_vel and observe onboard LED.
- [ ] Explain that the current sketch is an indicator, not Gazebo motor control.

Pin versions of the RouterBridge library, router ROS proxy, ROS, and App Lab. The Arduino library repository currently labels itself work in progress and lists VENTUNO Q as the supported board.

## Prepare Windows Gazebo GUI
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
- [ ] Print the quick start and retain TROUBLESHOOTING.md for the facilitator.
- [ ] Run a cold-boot rehearsal without internet and without AI assistant access.