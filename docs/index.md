<p align="center">
  <a href="https://rosconindia.in/"><img src="assets/roscon-india-2026-logo.png" alt="ROSCon India 2026, Bengaluru" width="180"></a>
</p>

# Creating robots with the Arduino VENTUNO Q and ROS 2

Hands-on workshop at **[ROSCon India 2026](https://rosconindia.in/)**, presented by Arduino and Qualcomm Developer Relations.

| | |
|---|---|
| Date | Wednesday 2 December 2026 (workshop day), afternoon session 14:00–17:30 |
| Venue | JN Tata Auditorium, IISc Bengaluru |
| Length | Three and a half hours, hands-on, in small groups |
| Session overview | [Workshop flyer (PDF)](https://drive.google.com/file/d/1EdZmidR9OcRPYOWFnlLY1VjoRfJmmGNi/view) |

## The goal

Build a small robot application on the Arduino VENTUNO Q, from first boot to a running system:

- **ROS 2** runs on the board's Linux side.
- A **Gazebo** simulation gives you a rover with a camera.
- An **Edge Impulse** model on the board decides whether the path is `clear` or has an `obstacle`.
- A **safety controller** only lets the rover drive when the path is clear.
- The board's **microcontroller** receives ROS 2 messages through the new Arduino ROS bridge library.

## How the workshop is divided

| Part | What you do | Guide | About |
|---|---|---|---|
| 1. Set up | Connect to the board, install ROS 2 with one script, try turtlesim | [Steps 0–2](guide/connect.md) | 60 min |
| 2. Arduino App Lab | Look at the sketch that runs on the microcontroller | [Step 3](guide/app-lab.md) | 15 min |
| 3. Simulation and Edge AI | Run the Gazebo rover, read the Edge Impulse result, drive it through the safety gate | [Steps 4–10](guide/simulation.md) | 75 min |
| 4. ROS 2 to the microcontroller | Light the board's LED from a ROS 2 topic | [Step 11](guide/routerbridge.md) | 30 min |
| 5. Wrap-up | Stop everything, review what ran where, questions | [Step 12](guide/wrap-up.md) | 30 min |

New here? Start with [Before you begin](guide/before-you-begin.md).

## Your kit

| Item | Qty |
|---|---|
| Arduino VENTUNO Q | 1 |
| Power adapter for the VENTUNO Q | 1 |

Bring your own laptop with the software in the [laptop checklist](guide/before-you-begin.md#laptop-checklist).

## Install ROS 2 with one command

Run this on the VENTUNO Q (Part 1, [Step 1](guide/install-ros2.md)):

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

**What it does:** installs ROS 2 Jazzy on the board's Ubuntu and checks that it works. It follows Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) tutorial, in nine stages:

1. **Check the board:** confirms it is a VENTUNO Q on Ubuntu 24.04 with internet.
2. **Update the system:** installs the latest Ubuntu updates and fixes a known update error on this board.
3. **Fix the audio libraries:** sets them to the version ROS 2 needs, so the install does not fail.
4. **Set the language settings:** makes sure the system uses UTF-8, which ROS 2 requires.
5. **Add the ROS 2 package source:** tells Ubuntu where to download ROS 2 from.
6. **Install ROS 2:** ROS 2 Jazzy, turtlesim, and the build tools (the longest stage).
7. **Load ROS 2 automatically:** every new terminal can use the `ros2` command.
8. **Add a browser display:** shows ROS 2 windows such as turtlesim at `http://<board-ip>:6080`.
9. **Test it:** runs a talker and a listener and confirms they exchange messages.

You type your password once; the rest runs on its own. If something fails, the message says what to fix, and you can run the same command again.

## How it fits together

```mermaid
flowchart LR
  subgraph VQ["Arduino VENTUNO Q"]
    GZ["Gazebo rover<br/>+ camera"] --> EI["Edge Impulse<br/>clear / obstacle"]
    EI --> SC["Safety controller"]
    SC --> GZ
    MCU["Microcontroller<br/>LED"]
  end
  subgraph LAPTOP["Your laptop"]
    T["Terminal (SSH)"]
    V["Gazebo view"]
  end
  T -- "ROS 2 commands" --> SC
  T -- "ROS 2 bridge" --> MCU
  GZ -. "picture" .-> V
```

Everything is computed on the board. The laptop is where you type and watch.

## More

- [About the workshop](workshop.md): who it is for, what you will learn, who is running it.
- [Troubleshooting](troubleshooting.md) and [Resources](resources.md).
- Organizers: [prep checklist](organizers/prep-checklist.md) and [facilitator guide](organizers/facilitator-guide.md).

---

ROS is a trademark of Open Source Robotics Foundation. Arduino and VENTUNO are trademarks of Arduino S.r.l. This guide is community material and is not endorsed by either. The ROSCon India 2026 logo belongs to [ROSCon India](https://rosconindia.in/) and is used to identify the event.
