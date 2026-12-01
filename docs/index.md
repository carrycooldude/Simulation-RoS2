# ROS 2 on Arduino VENTUNO Q: Gazebo + Edge Impulse workshop

A beginner-first, hands-on ROS 2 workshop on the **Arduino VENTUNO Q**. You install ROS 2 with one command, drive turtlesim, then run a simulated rover whose camera is classified by an Edge Impulse model, so that the rover only moves when the path is clear. Everything runs on the board; your laptop is only the screen.

**No monitor, keyboard, or mouse is needed. You work over SSH (or a USB-C cable).**

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

![Turtlesim drawing a circle in the browser](assets/turtlesim/01-circle.gif)

## What you will do

1. **Connect headless** to the VENTUNO Q over SSH or USB-C.
2. **Install ROS 2 Jazzy with one script**, which also tests itself.
3. **Drive turtlesim** and watch it in your web browser, with no monitor on the board.
4. **Run a Gazebo simulation on the board**: a rover with a camera, viewed from your laptop.
5. **Classify the camera with Edge Impulse** (clear / obstacle) on the board.
6. **Drive the rover through a safety gate** that blocks motion when an obstacle is seen.
7. **Talk to the microcontroller** through Arduino RouterBridge and light its LED from ROS 2.

## What is in your kit

| Item | Qty |
|---|---|
| Arduino VENTUNO Q | 1 |
| Power adapter for the VENTUNO Q | 1 |

You bring a Windows laptop with the software in the [laptop checklist](guide/before-you-begin.md#laptop-checklist). For the USB option you also need a USB-C data cable.

## Why ROS 2 on VENTUNO Q is easy

The VENTUNO Q runs **Ubuntu 24.04 arm64**, an officially supported platform for **ROS 2 Jazzy**. ROS 2 installs as normal Ubuntu packages, straight onto the board:

| | This workshop (VENTUNO Q) |
|---|---|
| Install | One script, official ROS 2 apt packages |
| Docker or containers | Not needed |
| Cross-compiling or custom OS image | Not needed |
| Monitor, keyboard, mouse | Not needed: SSH or USB-C only |
| GUI apps (turtlesim) | In your web browser at `http://<board-ip>:6080` |
| Install check | Built in: the script runs a talker/listener test |

The script performs every step of Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) for you. If you prefer typing the commands yourself, see [Manual setup](manual-setup.md).

## How the system fits together

```mermaid
flowchart LR
  subgraph VQ["VENTUNO Q (Ubuntu 24.04 + ROS 2 Jazzy)"]
    GZ["Gazebo server<br/>world + simulated camera"] --> BR["ROS-Gazebo<br/>image bridge"]
    BR --> EI["Edge Impulse classifier<br/>clear / obstacle"]
    EI --> SC["Safety controller"]
    CMD["/arduino/cmd_vel<br/>(your commands)"] --> SC
    SC --> ROVER["/model/vehicle_blue/cmd_vel<br/>Gazebo rover"]
    WS["/workshop/cmd_vel"] --> PX["RouterBridge proxy"]
    PX --> MCU["MCU sketch<br/>built-in LED"]
  end
  subgraph LAPTOP["Your laptop"]
    SSH["SSH terminals"]
    GUI["Gazebo GUI client"]
    WEB["Web browser<br/>(turtlesim display)"]
  end
  SSH -. commands .-> VQ
  GZ -. scene .-> GUI
```

The board computes everything: simulation, camera images, inference and control. The laptop only draws the Gazebo view and runs your terminals.

## Start here

| Page | What you do |
|---|---|
| [About the workshop](workshop.md) | Agenda, who it is for, what you will learn |
| [Before you begin](guide/before-you-begin.md) | Laptop checklist, group number, terminals |
| [Step 0: Connect](guide/connect.md) | SSH or USB-C, no display |
| [Step 1: Install ROS 2](guide/install-ros2.md) | One script |
| [Step 2: Turtlesim](guide/turtlesim.md) | Drive the turtle, watch it in the browser |
| [Step 3: App Lab sketch](guide/app-lab.md) | Look at the MCU code |
| [Steps 4–10: Rover simulation](guide/simulation.md) | Gazebo, Edge Impulse, safety gate |
| [Step 11: RouterBridge](guide/routerbridge.md) | ROS 2 to the microcontroller |
| [Step 12: Wrap-up](guide/wrap-up.md) | Stop, review, checklist |
| [Troubleshooting](troubleshooting.md) | Known problems and fixes |
| [Resources](resources.md) | Reference guide and further reading |

Organizers: see the [prep checklist](organizers/prep-checklist.md) and [facilitator guide](organizers/facilitator-guide.md).

---

ROS is a trademark of Open Source Robotics Foundation. Arduino and VENTUNO are trademarks of Arduino S.r.l. This workshop is not affiliated with or endorsed by either. Turtlesim GIFs from [unoq-ros2](https://github.com/salmanfarisvp/unoq-ros2).
