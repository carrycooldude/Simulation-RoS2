# Facilitator Guide

## Workshop promise
Participants follow WORKSHOP.md without prior ROS, Linux, Gazebo, or ML knowledge and without an AI coding assistant. The organizer supplies a prepared VENTUNO Q image and model.

## Suggested 90-minute agenda

| Time | Activity | Checkpoint |
|---|---|---|
| 0–10 min | Explain VENTUNO Q MPU/MCU, App Lab, ROS 2, Gazebo | Board and laptop roles are clear |
| 10–20 min | Inspect App Lab sketch and RouterBridge library | Find /workshop/cmd_vel |
| 20–35 min | Start the VQ simulation; open Windows GUI | World appears and clock advances |
| 35–45 min | Inspect ROS graph and Edge Impulse result | clear and obstacle labels appear |
| 45–60 min | Publish safe command and compare odometry | X position changes only when clear |
| 60–70 min | Move obstacle and demonstrate gate | Obstacle blocks motion |
| 70–80 min | Check proxy and MCU LED | RouterBridge path responds |
| 80–90 min | Review architecture and limitations | Participants explain compute/display split |

## Package roles

- ventunoq_workshop: simulation world, launch wiring, and safe command gate.
- edgeimpulse_ros: Edge Impulse inference node. The package's exact name is edgeimpulse_ros.
- arduino_router_ros: Linux-side Arduino Router ROS proxy node.
- Arduino_RouterBridge_ROS: MCU sketch library used by the App Lab project; it is distinct from the Linux ROS package.

The Ubuntu APT and Python dependency list is in Ubuntu/README.md. The participant workbook includes the facilitator fresh-board install path. Review the captured board installer before using it on a new image.

## State the topology accurately
1. VENTUNO Q Linux: ROS 2 Jazzy, Gazebo physics/server, simulated camera pipeline, Edge Impulse ROS inference, safety controller.
2. VENTUNO Q MCU: Arduino sketch and RouterBridge subscriber; current sketch toggles the onboard LED.
3. Laptop: Gazebo GUI client, SSH terminal, App Lab UI.
4. Rover input is /arduino/cmd_vel; classifier is /edgeimpulse_detector/classification; Gazebo drive output is /model/vehicle_blue/cmd_vel.
5. Sketch exercise is on /workshop/cmd_vel. It does not currently drive the simulated rover.
6. Inference was observed on the VQ; logs alone do not show NPU use.

## Cold-boot rehearsal
Complete PREP_CHECKLIST.md, then rehearse:
1. Boot VQ; obtain board and laptop IPs.
2. SSH in, source ROS/workspace, set ROS_DOMAIN_ID=<GROUP_ID> and GZ_PARTITION=ventunoq_group<GROUP_ID>. Rehearse with at least two boards on the venue LAN to confirm groups do not see each other.
3. Start ~/run_ventunoq_sim.sh and keep terminal open.
4. Start the Windows GUI with matching partition and opposite relay IP.
5. Confirm the world is visible and Gazebo clock advances.
6. Check ros2 node list and ros2 node info /ventunoq_classification_drive.
7. Read one classification.
8. Move training_obstacle away, wait for clear, publish brief /arduino/cmd_vel, and compare odometry.
9. Put obstacle back; verify the gate blocks motion.
10. Run the cleaned App Lab copy; check proxy log and MCU LED with /workshop/cmd_vel.
11. Stop all processes and repeat after cold boot.

If the model currently downloads from a hosted project, test with internet disconnected. Replace that dependency with a local .eim asset or prepared image before promising an offline workshop.

## Suggested narration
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