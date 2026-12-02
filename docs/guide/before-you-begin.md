# Before you begin

## Ask the facilitator for

- The VENTUNO Q hostname or IP address (written below as `<VENTUNO_Q_IP>`).
- The board password. The username is always `arduino`.
- Your **group number** (written below as `<GROUP_ID>`). It keeps your ROS messages and Gazebo world separate from other groups on the same network.

Wherever this guide shows `<GROUP_ID>`, type your group number (for example `7`), **without** the angle brackets. Use the same number in every terminal and on the laptop. The same goes for `<VENTUNO_Q_IP>` and `<LAPTOP_IP>`.

> [!WARNING]
> If two groups use the same group number, one group's commands can move the other group's rover or turtle.

Keep the laptop and the board on the same network. Guest Wi-Fi may block device-to-device traffic.

## Working alone or as a team

You may have a board to yourself, or share one with your team. When a team shares a board:

- **One person runs the long-running programs** in Terminal A: the installer (Step 1), turtlesim (Step 2), and the simulation (Step 5). Only one simulation can run on a board.
- **Everyone else** connects to the same board over SSH and runs the Terminal B commands: reading topics, driving the turtle and the rover, the IO control step.
- **Everyone can see the simulation**: each laptop opens its own Gazebo view in Step 6.
- Use the same group number on every laptop in the team.

## Laptop: install before you arrive

ROS 2 runs on the VENTUNO Q, not on your laptop, so you do **not** need ROS 2 on the laptop. Any Windows, macOS, or Linux laptop works. Install these before the workshop:

- [ ] **A terminal with `ssh`**: PowerShell on Windows 10/11, Terminal on macOS or Linux.
- [ ] **[Arduino App Lab](https://www.arduino.cc/en/software/#app-lab-section)**, following the [App Lab setup guide](https://docs.arduino.cc/software/app-lab/setup/overview/) for your system.
- [ ] **Gazebo Harmonic**, only to view the simulation (the simulation itself runs on the board):
    - Windows: a Pixi project at `%USERPROFILE%\gz-harmonic-gui`, following the [Gazebo Windows guide](https://gazebosim.org/docs/harmonic/install_windows/).
    - macOS: the [Gazebo macOS guide](https://gazebosim.org/docs/harmonic/install_osx/).
    - Linux (Ubuntu): the [Gazebo Ubuntu guide](https://gazebosim.org/docs/harmonic/install_ubuntu/).
- [ ] **A web browser**, for the turtlesim display.
- [ ] Only for the USB-C option: Android SDK Platform-Tools (`adb`), from the [official download page](https://developer.android.com/tools/releases/platform-tools), with `adb` on the PATH.

> [!IMPORTANT]
> **Skip App Lab updates during the workshop.** When App Lab opens, it may say that updates are available for App Lab or the board. Choose skip / later every time: an update takes a long time and can interrupt the session.

On Windows, allow Gazebo through Windows Firewall when it asks (**Allow** for private networks).

To find your laptop IP (`<LAPTOP_IP>`): on Windows run `ipconfig` and use the **IPv4 Address** of the adapter on the workshop network; on macOS run `ipconfig getifaddr en0`; on Linux run `hostname -I`.

## Get the workshop files

Everything is in the GitHub repository **[carrycooldude/Simulation-RoS2](https://github.com/carrycooldude/Simulation-RoS2)**, and this guide is published at [carrycooldude.github.io/Simulation-RoS2](https://carrycooldude.github.io/Simulation-RoS2/).

| What | Where in the repository | Used in |
|---|---|---|
| ROS 2 installer | [`Ubuntu/install_ros2_jazzy.sh`](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/install_ros2_jazzy.sh) | [Step 1](install-ros2.md) |
| Workshop workspace setup | [`Ubuntu/setup_workshop.sh`](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/setup_workshop.sh) | Run by the installer in Step 1 (stage 11); on its own in [Step 4](simulation.md#step-4-check-the-workshop-workspace) if needed |
| ROS 2 workspace (Gazebo world, launch, safety controller, Edge Impulse node, Arduino proxy) | [`Ubuntu/ros2_ws/src`](https://github.com/carrycooldude/Simulation-RoS2/tree/main/Ubuntu/ros2_ws/src) | Steps 4–11 |
| Edge Impulse model | [`models/`](https://github.com/carrycooldude/Simulation-RoS2/tree/main/models) | Step 5 |
| App Lab project (to import) | [`AppLab/Demo-RoS2.zip`](https://github.com/carrycooldude/Simulation-RoS2/raw/main/AppLab/Demo-RoS2.zip) | [Step 3](app-lab.md) |

The board does not need the files in advance: the installer in Step 1 downloads them to `~/Simulation-RoS2`.

## Terminals

You use three windows on the laptop:

| Window | What it is | Used for |
|---|---|---|
| **Terminal A** | A laptop terminal with an SSH session to the VENTUNO Q | Long-running programs: the installer, turtlesim, the simulation |
| **Terminal B** | A second laptop terminal with its own SSH session to the VENTUNO Q | All ROS checks and movement commands |
| **Laptop terminal** | A third terminal, not connected by SSH | The Gazebo view |

Each section of this guide names the window to use. Once a window shows a prompt like `arduino@...$`, you are on the VENTUNO Q and commands are Bash.

> [!TIP]
> Windows PowerShell sets variables with `$env:NAME = "value"`. Bash on the VENTUNO Q uses `export NAME=value`. If you see "export is not recognized", you typed a board command into a Windows window.

## Words you need

| Word | Meaning |
|---|---|
| ROS 2 | Message system connecting robot programs |
| Node | One running ROS program |
| Topic | A named message stream, such as `/turtle1/cmd_vel` |
| Service | A request/response call, such as `/reset` |
| Twist | The ROS message used for a velocity command |
| Gazebo server | Computes the simulation and sensor data (runs on the board) |
| Gazebo GUI | Draws the simulation window (runs on the laptop) |
| Edge Impulse model | Classifier for each simulated camera image |
| RouterBridge | Link between the VENTUNO Q's Linux side and its microcontroller |
| MCU | The microcontroller that runs the Arduino sketch |

## Packages used in this workshop

- `ventunoq_workshop`: the Gazebo world, ROS-Gazebo launch, and safe rover controller.
- `edgeimpulse_ros`: runs the Edge Impulse model and publishes clear/obstacle classifications.
- `arduino_router_ros`: the VENTUNO Q Linux-side ROS proxy for Arduino Router RPC.
- `Arduino_RouterBridge_ROS`: the MCU sketch library used by the App Lab sketch.

The two command paths are deliberately separate: `/arduino/cmd_vel` goes to the ROS safety controller and the Gazebo rover; `/workshop/cmd_vel` goes through `arduino_router_ros` and RouterBridge to the MCU's IO (the built-in LED).

---

Next: [Step 0: Connect](connect.md)
