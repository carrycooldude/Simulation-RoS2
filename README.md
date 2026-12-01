# ROSCon India: VENTUNO Q + ROS 2 + Gazebo + Edge Impulse

Beginner-first workshop kit for the Demo-RoS2 simulated rover. The Arduino VENTUNO Q runs simulation and perception; a Windows laptop shows Gazebo.

## Start here
1. Organizer: PREP_CHECKLIST.md and FACILITATOR_GUIDE.md.
2. Participant: WORKSHOP.md from Step 0. Kit: 1x VENTUNO Q and 1x power adapter; the board is used headless over SSH or USB.
3. ROS 2 install: participants run Ubuntu/install_ros2_jazzy.sh, a one-command version of Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/).
4. Errors: TROUBLESHOOTING.md.

## Verified architecture
- Gazebo Sim server, ROS 2 Jazzy, simulated camera, Edge Impulse inference, and safety controller run on the VENTUNO Q (Ubuntu 24.04 arm64, Gazebo Harmonic).
- The laptop runs the Gazebo GUI client and Arduino App Lab.
- The classifier publishes /edgeimpulse_detector/classification with labels clear and obstacle.
- /ventunoq_classification_drive subscribes to /arduino/cmd_vel and the classifier, then publishes /model/vehicle_blue/cmd_vel.
- The RouterBridge sketch subscribes to /workshop/cmd_vel and uses the built-in LED to show a fresh nonzero command. This is a separate MCU I/O demonstration; it does not drive Gazebo in the current sketch.
- The simulated camera comes from the Gazebo world; no physical camera, arm, or rover is required.

## ROS packages and Arduino bridge layers
The VENTUNO Q workspace contains three ROS 2 packages:

- ventunoq_workshop — Gazebo world, launch pipeline, and classification-gated rover controller.
- edgeimpulse_ros — Edge Impulse image inference node. Its package name is edgeimpulse_ros, not edgeimpulse_router_ros.
- arduino_router_ros — Arduino Linux-side ROS proxy that exposes MCU Router RPC endpoints to ROS 2.

Arduino_RouterBridge_ROS is a separate MCU sketch library. It works with the Linux-side arduino_router_ros proxy. Here it controls an indicator LED; simulated rover motion is handled by the ventunoq_workshop safety controller.

## Ubuntu / Debian package prerequisites
The tested target is Ubuntu 24.04 Noble arm64 on VENTUNO Q, with ROS 2 Jazzy and Gazebo Harmonic. The ROS 2 Jazzy packages documented here are Ubuntu .deb packages installed through APT; Debian itself is not a tested target.

See [Ubuntu/README.md](Ubuntu/README.md) for the grouped package list, pip SDKs, and workspace build steps. Build a fresh board with [PREP_CHECKLIST.md](PREP_CHECKLIST.md); participants follow [WORKSHOP.md](WORKSHOP.md).

## Model, NPU, and participant access
The logs confirm that the VENTUNO Q ran Edge Impulse inference. They do not prove NPU utilization. Do not call this NPU-accelerated without an NPU-capable export/runtime and a measurement.

The model seen in the board logs was carrycooldude/Demo-RoS2-VentunoQ-Simulation. Participants do not need an AI coding assistant or Edge Impulse Studio login if the organizer preloads the model or provides a target-compatible .eim file. Two exported Linux ARM64 .eim variants are included under models/. The organizer must select the artifact compatible with the VENTUNO Q's installed Edge Impulse runtime and verify model loading before the workshop.

## Files
- WORKSHOP.md — complete participant workbook and terminal-specific commands.
- PREP_CHECKLIST.md — organizer's preflight.
- FACILITATOR_GUIDE.md — agenda, narration, and checkpoints.
- TROUBLESHOOTING.md — known failure symptoms.
- scripts/Start-GazeboViewer.ps1 — optional Windows viewer launcher.
- Ubuntu/install_ros2_jazzy.sh — one-command ROS 2 Jazzy install and self-test on the VENTUNO Q.

## Observed versions
App Lab 0.12.0; Arduino_RouterBridge_ROS 0.0.2; Ubuntu 24.04.5 arm64; ROS 2 Jazzy; Gazebo Harmonic / gz-sim 8.x; ROS_DOMAIN_ID=0; GZ_PARTITION=ventunoq_demo_ros2 (single-board defaults; the workbook sets per-group values).

Windows Gazebo support is experimental. Use matching Gazebo major versions and rehearse on the venue network.

## App Lab project notes (organizers)
The Demo-RoS2 App Lab project also contains a legacy vision_to_cmd_vel.py expecting /edgeimpulse_detector/detections. The verified demo uses /edgeimpulse_detector/classification and /ventunoq_classification_drive. Do not launch the legacy file for this workshop. Preload each board with a clean App Lab copy whose Python entrypoint has been reviewed (see PREP_CHECKLIST.md).

App Lab Run launches the App Lab app on the board. It does not start the Gazebo GUI on Windows. The Gazebo server launcher runs on the VENTUNO Q; the GUI launcher runs on the laptop.


## Repository contents
- `AppLab/Demo-RoS2/` contains the App Lab project source snapshot.
- `models/` contains two exported Edge Impulse .eim variants for the workshop model.
- `scripts/Start-GazeboViewer.ps1` starts the Windows Gazebo GUI client.

The App Lab snapshot includes a legacy `vision_to_cmd_vel.py` demo and an `App.run()` starter. The verified Gazebo controller runs as a ROS 2 package on the VENTUNO Q; the RouterBridge sketch is a separate MCU LED exercise. See `AppLab/Demo-RoS2/SOURCE_NOTES.md` before choosing an entry point.

## Ubuntu-side source and setup limits
The transferred VENTUNO Q workspace, three ROS 2 packages, Gazebo world, and board launch/setup scripts are now included under `Ubuntu/`. See [Ubuntu/README.md](Ubuntu/README.md) for the package map and rebuild notes.

This is the source from the prepared board, but it is not yet a completely clean-from-zero installer: the captured setup script contains an older controller generator that can overwrite the included current source, and the Dockerfile/build context for a brand-new Arduino RouterBridge proxy image was not in the archive. The prepared VQ already had that proxy image/container. Review those two items before advertising a fresh-board setup as one-command reproducible.