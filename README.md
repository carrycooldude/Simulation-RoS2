# ROS 2 on Arduino VENTUNO Q: Gazebo + Edge Impulse workshop

Hands-on, beginner-first ROS 2 workshop for the Arduino VENTUNO Q, prepared for ROSCon India. Install ROS 2 with one command, drive turtlesim in your browser, then run a simulated rover whose camera is classified on the board by an Edge Impulse model, so it only drives when the path is clear. **Headless: SSH or USB-C only, no monitor.**

**Workshop site: https://carrycooldude.github.io/Simulation-RoS2/**

![Turtlesim drawing a circle](docs/assets/turtlesim/01-circle.gif)

## Install ROS 2 on the VENTUNO Q

Over SSH on the board:

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

One script performs every step of Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/): system update, ALSA alignment, ROS 2 Jazzy desktop, turtlesim, colcon, rosdep. It also adds a browser display for GUI apps at `http://<board-ip>:6080` and finishes with a talker/listener self-test. No Docker, no custom image.

## Kit

| Item | Qty |
|---|---|
| Arduino VENTUNO Q | 1 |
| Power adapter for the VENTUNO Q | 1 |

Plus a Windows laptop; see [Before you begin](docs/guide/before-you-begin.md).

## Documentation

| | |
|---|---|
| [Home](docs/index.md) | Overview, architecture, why ROS 2 on VENTUNO Q is easy |
| [About the workshop](docs/workshop.md) | Audience, outcomes, agenda, software stack |
| [Participant guide](docs/guide/before-you-begin.md) | Steps 0–12, from connecting to the rover safety gate |
| [Manual setup](docs/manual-setup.md) | The installer's commands, typed by hand |
| [Troubleshooting](docs/troubleshooting.md) | Known problems and fixes |
| [Resources](docs/resources.md) | Reference guide, ROS 2 cheat sheet, further reading |
| [Prep checklist](docs/organizers/prep-checklist.md) · [Facilitator guide](docs/organizers/facilitator-guide.md) | For organizers |

The same Markdown files in `docs/` are published to the workshop site by GitHub Actions (`mkdocs build --strict`), so they read the same on GitHub and on the site.

## Architecture

- The Gazebo Sim server, ROS 2 Jazzy, the simulated camera, Edge Impulse inference, and the safety controller run on the VENTUNO Q (Ubuntu 24.04 arm64, Gazebo Harmonic).
- The laptop runs the Gazebo GUI client, SSH terminals, a browser, and Arduino App Lab.
- The classifier publishes `/edgeimpulse_detector/classification` with labels `clear` and `obstacle`.
- `/ventunoq_classification_drive` subscribes to `/arduino/cmd_vel` and the classifier, then publishes `/model/vehicle_blue/cmd_vel`.
- The RouterBridge sketch subscribes to `/workshop/cmd_vel` and uses the built-in LED to show a fresh nonzero command. This is a separate MCU I/O demonstration; it does not drive Gazebo.
- The camera comes from the Gazebo world; no physical camera, arm, or rover is needed.

## ROS packages and Arduino bridge layers

The VENTUNO Q workspace (`Ubuntu/ros2_ws/src`) contains three ROS 2 packages:

- `ventunoq_workshop`: Gazebo world, launch pipeline, and classification-gated rover controller.
- `edgeimpulse_ros`: Edge Impulse image inference node (the package name is `edgeimpulse_ros`, not `edgeimpulse_router_ros`).
- `arduino_router_ros`: Arduino Linux-side ROS proxy that exposes MCU Router RPC endpoints to ROS 2.

`Arduino_RouterBridge_ROS` is a separate MCU sketch library that works with the Linux-side `arduino_router_ros` proxy. Here it controls an indicator LED.

See [Ubuntu/README.md](Ubuntu/README.md) for the workshop's APT package list, Python SDKs, and workspace build steps.

## Model and NPU

The board logs confirm that the VENTUNO Q ran Edge Impulse inference. They do not prove NPU use. Do not call this NPU-accelerated without an NPU-capable export/runtime and a measurement.

Two exported Linux ARM64 `.eim` variants are in `models/`. The organizer must pick the one compatible with the board's installed Edge Impulse runtime and verify model loading before the workshop. Participants need no Edge Impulse account.

## Repository contents

| Path | What it is |
|---|---|
| `docs/` | Workshop site and participant guide (MkDocs Material) |
| `Ubuntu/install_ros2_jazzy.sh` | One-command ROS 2 Jazzy install, browser display, self-test |
| `Ubuntu/run_ventunoq_sim.sh` | Starts Gazebo, bridges, detector, controller, and the RouterBridge proxy |
| `Ubuntu/ros2_ws/src/` | ROS 2 workspace sources |
| `AppLab/Demo-RoS2/` | App Lab project snapshot and MCU sketch |
| `models/` | Edge Impulse `.eim` exports and checksums |
| `scripts/Start-GazeboViewer.ps1` | Windows Gazebo GUI launcher |

## Organizer notes

- The Demo-RoS2 App Lab project contains a legacy `vision_to_cmd_vel.py` expecting `/edgeimpulse_detector/detections`. Do not launch it. Preload each board with a clean App Lab copy whose Python entrypoint has been reviewed (see the [prep checklist](docs/organizers/prep-checklist.md)).
- App Lab **Run** launches the App Lab app on the board. It does not start the Gazebo GUI on Windows.
- `Ubuntu/setup_ventunoq_ros_gazebo.sh` is the provisioning script captured from the prepared board. It contains an older controller generator that can overwrite the current source, and the Docker build context for a new RouterBridge proxy image was not in the archive. Review both before treating a fresh-board setup as one-command reproducible.

## Observed versions

App Lab 0.12.0; Arduino_RouterBridge_ROS 0.0.2; Ubuntu 24.04.5 arm64; ROS 2 Jazzy; Gazebo Harmonic / gz-sim 8.x. Windows Gazebo support is experimental: use matching Gazebo major versions and rehearse on the venue network.

## Credits

Based on Arduino's [VENTUNO Q ROS 2 tutorial](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/). Site layout and turtlesim GIFs adapted from [unoq-ros2](https://github.com/salmanfarisvp/unoq-ros2). ROS is a trademark of Open Source Robotics Foundation; this project is not affiliated with Arduino or OSRF.
