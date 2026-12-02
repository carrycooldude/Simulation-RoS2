# Step 1: Set up ROS 2 and the workshop with one script

This is the whole board setup: **one command, over SSH, no display, no Docker**. The script installs ROS 2 following Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) tutorial step by step, checks that ROS 2 works, downloads the workshop files, and sets up the workshop simulation (Gazebo and Edge Impulse) used from Step 4.

> [!NOTE]
> Your board may already have ROS 2 and the workshop preloaded by the organizers. Run the installer anyway: it checks every stage, skips the workshop setup when `~/ros2_ws` is already there, and on a preloaded board finishes in a few minutes with the same "installed and working" result.

## Run the installer

### VENTUNO Q, Terminal A (one person per board)

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

Type the board password once when `sudo` asks. Then leave it running: the script needs no further input. If your team shares a board, only one person runs the installer; two installers at once would block each other. It needs internet on the board. On a board that is not preloaded it downloads ROS 2 and then Gazebo, so it can take a long time depending on the network; on a preloaded board it takes a few minutes. The facilitator will tell you how long it took in rehearsal.

> [!TIP]
> If `curl` is not found, clone the repository and run the script from it (the installer would download it to the same place anyway):
>
> ```bash
> git clone https://github.com/carrycooldude/Simulation-RoS2.git ~/Simulation-RoS2
> bash ~/Simulation-RoS2/Ubuntu/install_ros2_jazzy.sh
> ```

## What the script does

It prints eleven numbered stages. Stages 1–10 install ROS 2 and check it; stage 11 sets up the workshop:

| Stage | What it does | Why | Arduino tutorial section |
|---|---|---|---|
| 1/11 Check the board | Confirms a VENTUNO Q (arm64) running Ubuntu 24.04 | ROS 2 Jazzy is built for Ubuntu 24.04 | Software Requirements |
| 2/11 Update the system | Checks internet access, installs the latest Ubuntu updates, and fixes the known `qcom-adreno-common1` update error | Avoids version conflicts during the install | Setting Up the System, Troubleshooting |
| 3/11 Fix the audio libraries | Sets the ALSA packages to the Ubuntu 24.04 version and holds them there | The board's newer ALSA would block the ROS 2 install | Aligning the ALSA Packages |
| 4/11 Set language settings | Makes sure the system locale is UTF-8 | Required by ROS 2 | Installing ROS 2 Jazzy |
| 5/11 Add the ROS 2 package source | Adds the official ROS 2 apt repository and its signing key | Tells Ubuntu where to download ROS 2 from | Installing ROS 2 Jazzy |
| 6/11 Install ROS 2 | Installs `ros-jazzy-desktop`, turtlesim, colcon, and rosdep | The longest stage | Installing ROS 2 Jazzy, Installing Turtlesim, Installing Colcon |
| 7/11 Load ROS 2 automatically | Adds `source /opt/ros/jazzy/setup.bash` to `~/.bashrc` | New terminals can use `ros2` straight away | Making the Environment Persistent |
| 8/11 Get the workshop files | Downloads this repository to `~/Simulation-RoS2`, or updates it | Later steps use its scripts, workspace and App | (extra) |
| 9/11 Add a browser display | Starts a virtual screen you can open at `http://<board-ip>:6080` | Lets you see turtlesim without a monitor | (extra) |
| 10/11 Test it | Runs the talker/listener demo and checks a message arrives | Proves ROS 2 works | Verifying the Installation |
| 11/11 Set up the workshop | Runs `setup_workshop.sh`: Gazebo Harmonic, the ROS-Gazebo bridges, Edge Impulse and Arduino SDKs, builds `~/ros2_ws`, installs the model and `~/run_ventunoq_sim.sh`. Skipped if `~/ros2_ws` is already preloaded | Everything Steps 4–11 need | (extra) |

Prefer to install ROS 2 by hand, one command at a time? See [Manual ROS 2 installation](../manual-setup.md).

## Expected result

```text
============================================================
 ROS 2 Jazzy is installed and working on <your board name>.
 Browser display: http://<board-ip>:6080  (GUI apps: export DISPLAY=:99)
 Open a NEW terminal (or run: source ~/.bashrc) to use ros2.
 Workshop files: /home/arduino/Simulation-RoS2
 Workshop workspace: ready in ~/ros2_ws (log out and back in once before Step 5)
 ...
============================================================
```

The "Browser display" line is the address you open in your laptop browser in [Step 2](turtlesim.md#open-the-browser-display-laptop-browser) to watch turtlesim, for example `http://192.168.1.14:6080`.

If the workspace line says to log out and back in, do that once (`exit`, then `ssh` again) before Step 5.

If it stops with `ERROR`, read the message: it says what to fix. Then run the same command again; stages that already completed run again quickly and change nothing. The full log is in `~/ros2_install.log` (and `~/workshop_setup.log` for stage 11). See also [Troubleshooting](../troubleshooting.md#install-script-stops-with-error).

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
| `WORKSHOP=0` | Install ROS 2 only; skip the workshop setup (stage 11) |

---

Previous: [Step 0: Connect](connect.md) · Next: [Step 2: Turtlesim](turtlesim.md)
