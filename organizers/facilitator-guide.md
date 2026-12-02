# Facilitator Guide

## Workshop promise
Participants follow the [participant guide](../docs/guide/before-you-begin.md) with basic ROS 2 knowledge at most; every command is written out, and no Edge AI, Arduino, Gazebo, or AI coding assistant experience is needed. The organizer supplies a prepared VENTUNO Q image and model.

## Suggested agenda

ROSCon India 2026 workshop day, Wednesday 2 December, 14:00–17:30 (3.5 hours): a presentation first, then the hands-on session. Times assume the install script takes about 20 minutes; measure it on the venue network in rehearsal and adjust.

| Time | Part | Activity | Guide | Checkpoint |
|---|---|---|---|---|
| 14:00–14:30 | 1. Presentation | The VENTUNO Q (App Lab and SBC use), ROS 2, Edge AI with Edge Impulse, the Arduino ROS bridge vs micro-ROS | | Groups seated with their kits |
| 14:30–14:40 | 2. Set up | Kit check, power on, connect over SSH or USB | [Step 0](../docs/guide/connect.md) | Two board terminals open |
| 14:40–15:00 | 2. Set up | Run the ROS 2 install script; recap ROS 2 concepts while it runs | [Step 1](../docs/guide/install-ros2.md) | Script ends with "installed and working" |
| 15:00–15:15 | 2. Set up | Turtlesim in the browser: topics, services, pose | [Step 2](../docs/guide/turtlesim.md) | Turtle moves after the Twist command |
| 15:15–15:30 | 3. Arduino App Lab | Bridge Message demo (Python to MCU over the Bridge), then inspect the workshop sketch and RouterBridge library | [Step 3](../docs/guide/app-lab.md) | Find `/workshop/cmd_vel` |
| 15:30–15:50 | 4. Simulation and Edge AI | Start the board simulation; open the laptop Gazebo view | [Steps 4–6](../docs/guide/simulation.md) | World appears and clock advances |
| 15:50–16:05 | 4. Simulation and Edge AI | ROS graph and Edge Impulse classification | [Steps 7–8](../docs/guide/simulation.md#step-7-check-the-ros-graph) | `clear` and `obstacle` labels appear |
| 16:05–16:40 | 4. Simulation and Edge AI | Clear the path, drive, prove the obstacle gate | [Steps 9–10](../docs/guide/simulation.md#step-9-clear-the-path-and-move-the-simulated-rover) | Rover moves only when clear |
| 16:40–17:05 | 5. ROS 2 to the microcontroller | IO control over ROS 2: proxy log, drive the built-in LED | [Step 11](../docs/guide/routerbridge.md) | LED responds to `/workshop/cmd_vel` |
| 17:05–17:30 | 6. Wrap-up | Stop, review what ran where, NPU discussion, questions | [Step 12](../docs/guide/wrap-up.md) | Participants explain the compute/display split |

## Package roles

- ventunoq_workshop: simulation world, launch wiring, and safe command gate.
- edgeimpulse_ros: Edge Impulse inference node. The package's exact name is edgeimpulse_ros.
- arduino_router_ros: Linux-side Arduino Router ROS proxy node.
- Arduino_RouterBridge_ROS: MCU sketch library used by the App Lab project; it is distinct from the Linux ROS package.

The Ubuntu APT and Python dependency list is in [Ubuntu/README.md](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/README.md). The fresh-board install path is in the [prep checklist](prep-checklist.md). Review the captured board installer before using it on a new image.

## State the topology accurately
1. VENTUNO Q Linux: ROS 2 Jazzy, Gazebo physics/server, simulated camera pipeline, Edge Impulse ROS inference, safety controller.
2. VENTUNO Q MCU: Arduino sketch and RouterBridge subscriber; current sketch toggles the onboard LED.
3. Laptop: Gazebo GUI client, SSH terminal, App Lab UI.
4. Rover input is /arduino/cmd_vel; classifier is /edgeimpulse_detector/classification; Gazebo drive output is /model/vehicle_blue/cmd_vel.
5. Sketch exercise is on /workshop/cmd_vel. It does not currently drive the simulated rover.
6. Inference was observed on the VENTUNO Q; logs alone do not show NPU use.

## Cold-boot rehearsal
Complete the [prep checklist](prep-checklist.md), then rehearse:
1. Boot VENTUNO Q headless (no monitor); obtain board and laptop IPs; connect over SSH and over USB (adb).
2. Run `Ubuntu/install_ros2_jazzy.sh` from a fresh clone of main and time it. Run turtlesim and drive it, both in the browser display (`http://<board-ip>:6080`) and headless.
3. SSH in, source ROS/workspace, set `ROS_DOMAIN_ID=<GROUP_ID>` and `GZ_PARTITION=ventunoq_group<GROUP_ID>`. Rehearse with at least two boards on the venue LAN to confirm groups do not see each other.
4. Start ~/run_ventunoq_sim.sh and keep terminal open.
5. Start the Windows GUI with matching partition and opposite relay IP.
6. Confirm the world is visible and Gazebo clock advances.
7. Check ros2 node list and ros2 node info /ventunoq_classification_drive.
8. Read one classification.
9. Move training_obstacle away, wait for clear, publish brief /arduino/cmd_vel, and compare odometry.
10. Put obstacle back; verify the gate blocks motion.
11. Run the cleaned App Lab copy; check proxy log and MCU LED with /workshop/cmd_vel.
12. Stop all processes and repeat after cold boot.

If the model currently downloads from a hosted project, test with internet disconnected. Replace that dependency with a local .eim asset or prepared image before promising an offline workshop.

## Suggested narration
- “There is no monitor on this board. Everything we do is over SSH, the same way you would work on a robot.”
- “Installing ROS 2 here is one script of standard Ubuntu packages: no cross-compiling, no custom image.”
- “The rover and camera are simulated. The VENTUNO Q runs the simulation and the ROS graph.”
- “The laptop draws the view; the server and model run on the board.”
- “The classifier provides labels and scores. The safety node forwards velocity only for a fresh clear result.”
- “A Twist topic is a software command. It is not a physical motor wire.”
- “RouterBridge lets the MCU sketch participate in ROS messaging; this sketch makes receipt visible with the LED.”
- “We observed inference on VENTUNO Q, but have not demonstrated the NPU specifically. That needs the right runtime and measurement.”

## Live safety
Use brief, low-speed commands. Confirm clear first. Keep the zero-Twist command ready. If the display or inference goes stale, stop publishing. Do not bypass the safety controller by publishing to /model/vehicle_blue/cmd_vel. This simulator is a teaching demo, not a certified safety system.

## Venue-specific fields
Update board/laptop IPs, SSH username, ROS distro/workspace, Gazebo partition/world/model names, image topic, model path/labels, safety node/topic/limits, proxy name, timing, and room format.