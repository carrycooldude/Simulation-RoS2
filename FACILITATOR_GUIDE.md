# Facilitator Guide

## Workshop promise
Participants follow WORKSHOP.md without prior ROS, Linux, Gazebo, or ML knowledge and without an AI coding assistant. The organizer supplies a prepared VENTUNO Q image and model.

## Suggested agenda

Times assume the install script takes about 20 minutes. Measure it on the venue network in rehearsal and adjust; use the waiting time to teach ROS 2 concepts.

| Time | Activity | Workbook | Checkpoint |
|---|---|---|---|
| 0–10 min | Kit check, power on, connect headless over SSH or USB | Step 0 | Two board terminals open |
| 10–30 min | Start the ROS 2 install script; explain MPU/MCU, ROS 2 nodes/topics while it runs | Step 1 | Script ends with "installed and working" |
| 30–45 min | Run turtlesim headless, drive it, read its pose | Step 2 | Pose changes after the Twist command |
| 45–55 min | Inspect App Lab sketch and RouterBridge library | Step 3 | Find /workshop/cmd_vel |
| 55–70 min | Start the VQ simulation; open Windows GUI | Steps 4–6 | World appears and clock advances |
| 70–80 min | Inspect ROS graph and Edge Impulse result | Steps 7–8 | clear and obstacle labels appear |
| 80–95 min | Clear path, publish safe command, compare odometry | Step 9 | X position changes only when clear |
| 95–105 min | Move obstacle and demonstrate gate | Step 10 | Obstacle blocks motion |
| 105–115 min | Check proxy and MCU LED | Step 11 | RouterBridge path responds |
| 115–125 min | Stop, review architecture and limitations | Step 12 | Participants explain compute/display split |

## Package roles

- ventunoq_workshop: simulation world, launch wiring, and safe command gate.
- edgeimpulse_ros: Edge Impulse inference node. The package's exact name is edgeimpulse_ros.
- arduino_router_ros: Linux-side Arduino Router ROS proxy node.
- Arduino_RouterBridge_ROS: MCU sketch library used by the App Lab project; it is distinct from the Linux ROS package.

The Ubuntu APT and Python dependency list is in Ubuntu/README.md. The fresh-board install path is in PREP_CHECKLIST.md. Review the captured board installer before using it on a new image.

## State the topology accurately
1. VENTUNO Q Linux: ROS 2 Jazzy, Gazebo physics/server, simulated camera pipeline, Edge Impulse ROS inference, safety controller.
2. VENTUNO Q MCU: Arduino sketch and RouterBridge subscriber; current sketch toggles the onboard LED.
3. Laptop: Gazebo GUI client, SSH terminal, App Lab UI.
4. Rover input is /arduino/cmd_vel; classifier is /edgeimpulse_detector/classification; Gazebo drive output is /model/vehicle_blue/cmd_vel.
5. Sketch exercise is on /workshop/cmd_vel. It does not currently drive the simulated rover.
6. Inference was observed on the VQ; logs alone do not show NPU use.

## Cold-boot rehearsal
Complete PREP_CHECKLIST.md, then rehearse:
1. Boot VQ headless (no monitor); obtain board and laptop IPs; connect over SSH and over USB (adb).
2. Run Ubuntu/install_ros2_jazzy.sh from a fresh clone of main and time it. Run turtlesim headless and drive it.
3. SSH in, source ROS/workspace, set ROS_DOMAIN_ID=<GROUP_ID> and GZ_PARTITION=ventunoq_group<GROUP_ID>. Rehearse with at least two boards on the venue LAN to confirm groups do not see each other.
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