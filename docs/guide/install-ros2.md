# Step 1: Set up ROS 2 with one script

This is the whole ROS 2 installation: **one command, over SSH, no display, no Docker**. The script follows Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) tutorial step by step, then checks that ROS 2 works.

> [!NOTE]
> Your board may already have ROS 2 preinstalled by the organizers. Run the installer anyway: it checks every stage, and on a preinstalled board it finishes in a few minutes with the same "installed and working" result.

## Run the installer

### VENTUNO Q, Terminal A (one person per board)

```bash
curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
```

Type the board password once when `sudo` asks. Then leave it running: the script needs no further input. If your team shares a board, only one person runs the installer; two installers at once would block each other. It needs internet on the board and takes several minutes, depending on the network. The facilitator will tell you how long it took in rehearsal.

> [!TIP]
> If `curl` is not found, or you prefer to keep a copy of the workshop files on the board, clone the repository and run the script from it:
>
> ```bash
> git clone https://github.com/carrycooldude/Simulation-RoS2.git ~/Simulation-RoS2
> bash ~/Simulation-RoS2/Ubuntu/install_ros2_jazzy.sh
> ```

## What the script does

It installs ROS 2 Jazzy on the board's Ubuntu and checks that it works. It prints nine numbered stages:

| Stage | What it does | Why | Arduino tutorial section |
|---|---|---|---|
| 1/9 Check the board | Confirms a VENTUNO Q (arm64) running Ubuntu 24.04 | ROS 2 Jazzy is built for Ubuntu 24.04 | Software Requirements |
| 2/9 Update the system | Checks internet access, installs the latest Ubuntu updates, and fixes the known `qcom-adreno-common1` update error | Avoids version conflicts during the install | Setting Up the System, Troubleshooting |
| 3/9 Fix the audio libraries | Sets the ALSA packages to the Ubuntu 24.04 version and holds them there | The board's newer ALSA would block the ROS 2 install | Aligning the ALSA Packages |
| 4/9 Set language settings | Makes sure the system locale is UTF-8 | Required by ROS 2 | Installing ROS 2 Jazzy |
| 5/9 Add the ROS 2 package source | Adds the official ROS 2 apt repository and its signing key | Tells Ubuntu where to download ROS 2 from | Installing ROS 2 Jazzy |
| 6/9 Install ROS 2 | Installs `ros-jazzy-desktop`, turtlesim, colcon, and rosdep | The longest stage | Installing ROS 2 Jazzy, Installing Turtlesim, Installing Colcon |
| 7/9 Load ROS 2 automatically | Adds `source /opt/ros/jazzy/setup.bash` to `~/.bashrc` | New terminals can use `ros2` straight away | Making the Environment Persistent |
| 8/9 Add a browser display | Starts a virtual screen you can open at `http://<board-ip>:6080` | Lets you see turtlesim without a monitor | (extra) |
| 9/9 Test it | Runs the talker/listener demo and checks a message arrives | Proves ROS 2 works | Verifying the Installation |

Prefer to install ROS 2 by hand, one command at a time? See [Manual ROS 2 installation](../manual-setup.md).

## Expected result

```text
============================================================
 ROS 2 Jazzy is installed and working on <your board name>.
 Browser display: http://<board-ip>:6080  (GUI apps: export DISPLAY=:99)
 ...
============================================================
```

The "Browser display" line is the address you open in your laptop browser in [Step 2](turtlesim.md#open-the-browser-display-laptop-browser) to watch turtlesim, for example `http://192.168.1.14:6080`.

If it stops with `ERROR`, read the message: it says what to fix. Then run the same command again; stages that already completed run again quickly and change nothing. The full log is in `~/ros2_install.log`. See also [Troubleshooting](../troubleshooting.md#install-script-stops-with-error).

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
