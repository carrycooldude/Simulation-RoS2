<p align="center">
  <a href="https://rosconindia.in/"><img src="docs/assets/roscon-india-2026-logo.png" alt="ROSCon India 2026, Bengaluru" width="180"></a>
</p>

# Creating robots with the Arduino VENTUNO Q and ROS 2

Hands-on workshop at [ROSCon India 2026](https://rosconindia.in/), presented by [Arduino](https://www.arduino.cc/) and [Qualcomm](https://www.qualcomm.com/): Wednesday 2 December 2026, 14:00–17:30, JN Tata Auditorium, IISc Bengaluru. [Session overview (PDF)](https://drive.google.com/file/d/1EdZmidR9OcRPYOWFnlLY1VjoRfJmmGNi/view).

Build a robot application on the VENTUNO Q: ROS 2 on the board, a Gazebo rover whose camera is classified by an on-board Edge Impulse model, a safety controller that only drives when the path is clear, and IO control of the board's microcontroller over ROS 2 through the Arduino ROS bridge library.

**Workshop site: https://carrycooldude.github.io/Simulation-RoS2/**

## Install ROS 2 on the VENTUNO Q

Over SSH on the board:

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

What it does, in eleven stages: it installs ROS 2 following Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) (board check, system update, audio library fix, UTF-8 locale, ROS 2 package source, ROS 2 Jazzy with turtlesim and build tools, ROS 2 in every new terminal), downloads the workshop files to `~/Simulation-RoS2`, adds a browser display for GUI apps at `http://<board-ip>:6080`, tests ROS 2 with a talker/listener, and finally sets up the workshop simulation (Gazebo, Edge Impulse, `~/ros2_ws`) unless the board is preloaded. Details: [Step 1](docs/guide/install-ros2.md).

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
| [Install the Gazebo viewer](docs/guide/install-gazebo.md) | Laptop setup before the workshop: Gazebo Harmonic viewer on Windows, macOS or Linux (no ROS 2 needed on the laptop) |
| [Manual ROS 2 installation](docs/manual-setup.md) | Install ROS 2 by hand, one command at a time (linked from Step 1) |
| [Troubleshooting](docs/troubleshooting.md) | Known problems and fixes |
| [Resources](docs/resources.md) | Reference guide, ROS 2 cheat sheet, further reading |
| [Prep checklist](organizers/prep-checklist.md) · [Facilitator guide](organizers/facilitator-guide.md) | For organizers (on GitHub only, not on the site) |

The Markdown files in `docs/` are published to the workshop site by GitHub Actions (`mkdocs build --strict`), so they read the same on GitHub and on the site.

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
| `organizers/` | Prep checklist and facilitator guide (GitHub only) |
| `Ubuntu/install_ros2_jazzy.sh` | One-command ROS 2 Jazzy install, browser display, self-test |
| `Ubuntu/setup_workshop.sh` | Builds the workshop workspace from GitHub on a board that is not preloaded |
| `Ubuntu/run_ventunoq_sim.sh` | Starts Gazebo, bridges, detector, controller, and the RouterBridge proxy |
| `Ubuntu/ros2_ws/src/` | ROS 2 workspace sources |
| `AppLab/Demo-RoS2/` | App Lab project snapshot and MCU sketch |
| `AppLab/Demo-RoS2.zip` | The App packaged for App Lab's **Import or install App** |
| `models/` | Edge Impulse `.eim` exports and checksums |
| `scripts/Start-GazeboViewer.ps1` | Windows Gazebo GUI launcher |

## Organizer notes

- The Demo-RoS2 App Lab project contains a legacy `vision_to_cmd_vel.py` expecting `/edgeimpulse_detector/detections`. Do not launch it. Preload each board with a clean App Lab copy whose Python entrypoint has been reviewed (see the [prep checklist](organizers/prep-checklist.md)).
- App Lab **Run** launches the App Lab app on the board. It does not start the Gazebo GUI on Windows.
- `Ubuntu/setup_ventunoq_ros_gazebo.sh` is the provisioning script captured from the prepared board. It contains an older controller generator that can overwrite the current source, and the Docker build context for a new RouterBridge proxy image was not in the archive. Review both before treating a fresh-board setup as one-command reproducible.

## Observed versions

App Lab 0.12.0; Arduino_RouterBridge_ROS 0.0.2; Ubuntu 24.04.5 arm64; ROS 2 Jazzy; Gazebo Harmonic / gz-sim 8.x. Windows Gazebo support is experimental: use matching Gazebo major versions and rehearse on the venue network.

## Credits

Based on Arduino's [VENTUNO Q ROS 2 tutorial](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/).
