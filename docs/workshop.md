# About the workshop

**ROS 2 on Arduino VENTUNO Q: simulation, perception, and safe control**, a hands-on workshop prepared for ROSCon India.

## In one sentence

Install ROS 2 on a headless VENTUNO Q with one command, then build up to a simulated rover that only drives when an on-board Edge Impulse model says the path is clear.

## Who it is for

- Beginners to ROS 2, robotics, or embedded Linux. No prior ROS, Linux, Gazebo, or machine-learning experience is required.
- Developers who want to see a complete robot software loop (simulation, perception, control, microcontroller I/O) on one small board.
- No AI coding assistant and no Edge Impulse account are needed.

## What you will learn

By the end you can:

- Connect to an embedded Linux board without a display, over SSH or USB-C (ADB).
- Install ROS 2 Jazzy on the VENTUNO Q and verify it.
- Use the core ROS 2 tools: nodes, topics, services, `ros2 topic pub/echo`, `ros2 node info`.
- Watch ROS 2 GUI apps from a headless board in a web browser.
- Run a Gazebo simulation on the board and view it from a laptop.
- Read an Edge Impulse classifier's output as ROS 2 messages.
- Explain how a safety controller gates velocity commands on perception, and test it.
- Send ROS 2 messages to the board's microcontroller through Arduino RouterBridge.
- Say what the logs do and do not prove, for example about NPU use.

## Format

| | |
|---|---|
| Length | About 2 hours |
| Style | Guided hands-on, one board per group |
| Board access | Headless: SSH over the network, or USB-C |
| Laptop | Windows, with SSH, Arduino App Lab, Gazebo Harmonic GUI |
| Network | Board and laptop on the same Wi-Fi/Ethernet; internet for the ROS 2 install |

## Kit

| Item | Qty |
|---|---|
| Arduino VENTUNO Q | 1 |
| Power adapter for the VENTUNO Q | 1 |

The board comes with the workshop simulation workspace and the Edge Impulse model preloaded by the organizers. Each group gets a **group number**, used to keep groups' ROS 2 traffic separate on the shared network.

## Agenda

The ROS 2 install time depends on the venue network; the organizers measure it in rehearsal.

| Time | Activity | Guide |
|---|---|---|
| 0–10 min | Kit check, power on, connect headless | [Step 0](guide/connect.md) |
| 10–30 min | Install ROS 2 with one script; ROS 2 concepts while it runs | [Step 1](guide/install-ros2.md) |
| 30–45 min | Turtlesim: topics, services, browser display | [Step 2](guide/turtlesim.md) |
| 45–55 min | Arduino App Lab sketch and RouterBridge library | [Step 3](guide/app-lab.md) |
| 55–70 min | Start the Gazebo simulation, open the laptop view | [Steps 4–6](guide/simulation.md) |
| 70–80 min | ROS graph and Edge Impulse classification | [Steps 7–8](guide/simulation.md#step-7-check-the-ros-graph) |
| 80–105 min | Drive the rover, prove the obstacle gate | [Steps 9–10](guide/simulation.md#step-9-clear-the-path-and-move-the-simulated-rover) |
| 105–115 min | ROS 2 to the microcontroller LED | [Step 11](guide/routerbridge.md) |
| 115–125 min | Stop, review, discussion | [Step 12](guide/wrap-up.md) |

## Software stack

| Layer | Version used |
|---|---|
| Board OS | Ubuntu 24.04 arm64 |
| ROS 2 | Jazzy Jalisco (LTS) |
| Simulator | Gazebo Harmonic (Gazebo Sim 8) |
| Perception | Edge Impulse Linux `.eim` model via `edgeimpulse_ros` |
| MCU bridge | Arduino RouterBridge, `arduino_router_ros`, `Arduino_RouterBridge_ROS` |
| IDE | Arduino App Lab |

## Safety and honesty notes

- The rover, camera, and obstacle are simulated. The safety controller is a teaching example, not a certified safety system.
- Inference runs on the VENTUNO Q, but this workshop does not demonstrate NPU acceleration. See [What ran where](guide/wrap-up.md#what-ran-where-and-what-we-did-not-prove).

## Source and license notes

All workshop material, scripts and the ROS 2 workspace are in the [GitHub repository](https://github.com/carrycooldude/Simulation-RoS2). It includes third-party ROS packages (`edgeimpulse_ros`, `arduino_router_ros`) with their upstream licenses.

Next: [Before you begin](guide/before-you-begin.md)
