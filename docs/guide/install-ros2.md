# Step 1: Set up ROS 2 with one script

This is the whole ROS 2 installation: **one command, over SSH, no display, no Docker**. The script follows Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) tutorial step by step, then checks that ROS 2 works.

## Run the installer

### VENTUNO Q, Terminal A

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

Type the board password once when `sudo` asks. Then leave it running: the script needs no further input. It needs internet on the board and takes several minutes, depending on the network. The facilitator will tell you how long it took in rehearsal.

> [!TIP]
> If `curl` is not found, or you prefer to keep a copy of the workshop files on the board, clone the repository and run the script from it:
>
> ```bash
> git clone https://github.com/carrycooldude/Simulation-RoS2.git ~/Simulation-RoS2
> bash ~/Simulation-RoS2/Ubuntu/install_ros2_jazzy.sh
> ```

## What the script does

It prints nine numbered stages. Each matches a section of the Arduino tutorial:

| Stage | What it does | Arduino tutorial section |
|---|---|---|
| 1/9 | Checks the board is arm64 Ubuntu 24.04 and online | Software Requirements |
| 2/9 | `apt update` and `upgrade` (repairs the known `qcom-adreno-common1` error automatically) | Setting Up the System, Troubleshooting |
| 3/9 | Sets the ALSA audio packages to the Ubuntu 24.04 version and holds them | Aligning the ALSA Packages |
| 4/9 | Makes sure the locale is UTF-8 | Installing ROS 2 Jazzy |
| 5/9 | Adds the official ROS 2 apt repository and key | Installing ROS 2 Jazzy |
| 6/9 | Installs `ros-jazzy-desktop`, turtlesim, colcon, and rosdep | Installing ROS 2 Jazzy, Installing Turtlesim, Installing Colcon |
| 7/9 | Adds `source /opt/ros/jazzy/setup.bash` to `~/.bashrc` | Making the Environment Persistent |
| 8/9 | Starts a browser display for GUI apps at `http://<board-ip>:6080` | (extra: replaces the monitor) |
| 9/9 | Runs the talker/listener demo to prove ROS 2 works | Verifying the Installation |

Want to type each command yourself instead? See [Manual setup](../manual-setup.md).

## Expected result

```text
============================================================
 ROS 2 Jazzy is installed and working on <your board name>.
 Browser display: http://<board-ip>:6080  (GUI apps: export DISPLAY=:99)
 ...
============================================================
```

If it stops with `ERROR`, read the message: it says what to fix. Then run the same command again; finished stages are skipped. The full log is in `~/ros2_install.log`. See also [Troubleshooting](../troubleshooting.md#install-script-stops-with-error).

## Load ROS 2 into your terminals

The installer added ROS 2 to `~/.bashrc`, which new terminals read automatically. Terminals that were already open need it loaded once.

### VENTUNO Q, Terminal A and Terminal B

```bash
source ~/.bashrc
printenv ROS_DISTRO
```

Expected: `jazzy`.

## Options

Set these before `bash` (for example `curl ... | SKIP_UPGRADE=1 bash`):

| Variable | Effect |
|---|---|
| `SKIP_UPGRADE=1` | Skip the full system upgrade (faster on an up-to-date board) |
| `WEB_DISPLAY=0` | Do not set up the browser display |
| `WEB_PORT=6080` | Port for the browser display |

---

Previous: [Step 0: Connect](connect.md) · Next: [Step 2: Turtlesim](turtlesim.md)
