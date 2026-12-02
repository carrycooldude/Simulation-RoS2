# Troubleshooting

First identify where the failing process runs (laptop or VENTUNO Q, and which terminal). Run commands only in the named window.

## Connecting

### USB: adb devices lists nothing or says unauthorized

Use a USB-C **data** cable (some cables are charge-only) and try another laptop port. Confirm adb is installed with `adb version`. If the board shows as `unauthorized`, unplug and reconnect, then accept any prompt; run `adb kill-server` and `adb devices` again. If `ssh -p 2222 arduino@localhost` is refused, run `adb forward tcp:2222 tcp:22` again; the forward ends when the cable is unplugged.

### PowerShell: export is not recognized

You typed a board (Bash) command into the laptop window. PowerShell uses assignments:

```powershell
$env:GZ_PARTITION = "ventunoq_group<GROUP_ID>"
$env:GZ_RELAY = "<VENTUNO_Q_IP>"
$env:GZ_IP = "<LAPTOP_IP>"
```

`export` belongs in a VENTUNO Q terminal.

### Bash: Set-Location is not recognized

That is PowerShell syntax. On the VENTUNO Q use:

```bash
cd ~/ros2_ws
export GZ_PARTITION=ventunoq_group<GROUP_ID>
```

## Installing ROS 2

### Install script stops with ERROR

Read the last lines on screen; the script names the problem. The full log is `~/ros2_install.log`. After fixing the cause, run the same command again: finished stages are skipped.

- `No internet/DNS on the board`: join Wi-Fi with `sudo nmtui`, check with `ping -c 3 packages.ros.org`, then rerun.
- `Run this script as the normal user`: do not put `sudo` in front of it.
- An apt error mentioning `qcom-adreno-common1`: the script already retries with `sudo apt --fix-broken install`. If it still fails, run that command by hand, then `sudo apt-get check`, then rerun.
- `unmet dependencies ... libasound2-dev`: the ALSA packages are newer than ROS 2 Jazzy expects. Rerun the script; stage 3/11 aligns and holds them. See [Manual ROS 2 installation](manual-setup.md#2-align-the-alsa-packages).
- `Could not get lock /var/lib/dpkg/lock`: another update is running in the background. Wait a few minutes and rerun.

### ros2: command not found

The terminal was opened before the installation. Run `source ~/.bashrc` (or `source /opt/ros/jazzy/setup.bash`); then `printenv ROS_DISTRO` should print `jazzy`.

## Turtlesim and the browser display

### turtlesim: could not connect to display / Qt platform plugin error

There is no monitor over SSH. In the turtlesim terminal, either use the browser display with `export DISPLAY=:99`, or run without a window with `export QT_QPA_PLATFORM=offscreen`. Then start `ros2 run turtlesim turtlesim_node` again.

### Browser page at port 6080 does not load

On the board, check the service with `systemctl status ros2-web-display`, and restart it with `sudo systemctl restart ros2-web-display`. Use the board's IP from `hostname -I`. Over USB, run `adb forward tcp:6080 tcp:6080` and open `http://localhost:6080`. If the service does not exist, the installer ran with `WEB_DISPLAY=0`; run it again without that option.

### Browser shows a black screen

That is normal until a GUI app starts. Start turtlesim in a terminal where `DISPLAY=:99` is set. If you started it with `QT_QPA_PLATFORM=offscreen`, the window is drawn in memory, not in the browser.

### turtlesim: ros2 topic list does not show /turtle1/pose

Terminal A and Terminal B must use the same `ROS_DOMAIN_ID`. Run `export ROS_DOMAIN_ID=<GROUP_ID>` in both, and check turtlesim is still running in Terminal A. A turtle that moves without your commands means another group shares your domain number.

## Gazebo display

### macOS: brew install gz-harmonic fails with "Too many open files"

macOS limits how many files a Terminal window may have open (often 256), and the Gazebo install opens more. Raise the limit for that window, then install again, in the same window:

```bash
ulimit -n 4096
brew install gz-harmonic
```

This only affects that Terminal window. If Homebrew instead refuses to install from the Gazebo source, run `brew trust osrf/simulation` first.

### gz: command not found, or Gazebo is not installed on the laptop

Install the viewer first: [Install the Gazebo viewer](guide/install-gazebo.md). On Windows, run it through Pixi from the `gz-harmonic-gui` folder (`pixi run gz sim -g`), not as plain `gz`.

### gz: command not found (laptop)

The Gazebo viewer is not installed on the laptop, or not in this terminal's PATH. Install it with [Install the Gazebo viewer](guide/install-gazebo.md). On Windows, run it through Pixi from the `gz-harmonic-gui` folder (`pixi run gz sim -g`), not as plain `gz`.

### macOS: Refusing to load formula from untrusted tap osrf/simulation

Homebrew needs you to trust the Gazebo package source once: `brew trust osrf/simulation`, then `brew install gz-harmonic` again.

### macOS: The maximum number of open files on this system has been reached

Raise the limit for that Terminal window, then rerun the install in the same window: `ulimit -n 4096` then `brew install gz-harmonic`. Downloads already completed are reused.

### Gazebo opens but the world is missing

Most often the three settings were not set in the terminal that started `gz sim -g` (for example, it was typed in a new window). Close Gazebo and run the settings and `gz sim -g` together in one window, as in [Step 6](guide/simulation.md#step-6-view-the-simulation-on-your-laptop). To test without the window, run `gz topic -e -t /world/diff_drive/stats -n 1` in that terminal; it should print the board's `sim_time`.

Otherwise, check that:

- the VENTUNO Q simulation terminal is still open;
- `GZ_PARTITION` matches on both sides;
- on the laptop, `GZ_RELAY` is the board IP; on the board, `GZ_RELAY` is the laptop IP;
- `GZ_IP` is each machine's own LAN IP;
- the network allows peer discovery;
- the GUI was launched from the correct Pixi environment.

The server runs on the board. `gz sim -g` starts the laptop GUI client only.

### DynamicFactory cannot parse a gz-msgs descriptor

Likely mixed Gazebo/protobuf/plugin installations. Close the GUI and run it only from the Gazebo Harmonic Pixi environment. Keep all packages in the same environment and confirm Gazebo Sim 8.x. Windows Gazebo support is experimental.

### Gazebo clock is paused

On the VENTUNO Q:

```bash
export GZ_PARTITION=ventunoq_group<GROUP_ID>
gz service -s /world/diff_drive/control --reqtype gz.msgs.WorldControl --reptype gz.msgs.Boolean --timeout 1000 --req 'pause: false'
gz topic -e -t /stats -n 1
```

Expected: `paused` is false and iterations advance.

## ROS graph, classification and rover

### ROS topics appear unpublished

In a new VENTUNO Q shell:

```bash
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
export ROS_DOMAIN_ID=<GROUP_ID>
export ROS_LOCALHOST_ONLY=0
ros2 node list
ros2 topic list | grep -E 'cmd_vel|odometry|classification'
```

If only `/arduino_proxy` appears, the Gazebo launch is not running or the shell cannot see the graph. Check Terminal A and source both environments.

### No classification message

Check the simulation clock; the simulated camera topic; the `/edgeimpulse_detector` node; the detector's configured image topic; model file and read permission; detector logs for model-load success; and matching `ROS_DOMAIN_ID` and workspace. The prepared labels are `clear` and `obstacle`.

### Command publishes but rover/odometry does not change

Inspect:

```bash
ros2 node info /ventunoq_classification_drive
ros2 topic info /arduino/cmd_vel --verbose
ros2 topic info /model/vehicle_blue/cmd_vel --verbose
```

Motion input is `/arduino/cmd_vel`, not `/workshop/cmd_vel`. The classifier must currently report `clear`, the controller must run, and the world must be unpaused. Compare odometry before and after a short command.

### Classification says obstacle

This is the intended gate. Move `training_obstacle` using [Step 9 item 1](guide/simulation.md#step-9-clear-the-path-and-move-the-simulated-rover), wait for a fresh `clear` result (at least 0.55), then try a short command. If the rover was driven or turned several times, reset it with [Step 10 item 1](guide/simulation.md#step-10-prove-the-obstacle-gate) first.

### timeout exits with status 124

Expected when `timeout` stops the timed publisher. It does not by itself indicate a ROS failure. Check odometry or classification after the command.

### Could not determine topic type after it previously worked

The server or bridge may have stopped, or the shell may use another domain. Re-source ROS and the workspace, set `ROS_DOMAIN_ID=<GROUP_ID>`, and check `ros2 node list` first.

### Another group's nodes or rover appear in my graph

Two groups are using the same `ROS_DOMAIN_ID` or `GZ_PARTITION`. Stop publishing, confirm your group number with the facilitator, set both values in every terminal and on the laptop, then restart `~/run_ventunoq_sim.sh`. The script recreates the RouterBridge proxy container when its domain changes.

## App Lab and RouterBridge

### App Lab says updates are available

Skip them during the workshop (choose skip or later). App Lab and board updates take a long time and can interrupt the session.

### The workshop App is not in App Lab

Import it from the repository: download [`Demo-RoS2.zip`](https://github.com/carrycooldude/Simulation-RoS2/raw/main/AppLab/Demo-RoS2.zip), then in App Lab select **Apps**, **Create new App +**, **Import or install App**, and choose the zip. Full steps: [Step 3](guide/app-lab.md#if-the-app-is-missing-import-it). The App is named **Simulation-RoS2**.

### App Lab starts the wrong Python node

Stop the App Lab app. The Demo-RoS2 project contains a legacy `vision_to_cmd_vel.py` expecting `/edgeimpulse_detector/detections`. The workshop graph uses `/edgeimpulse_detector/classification` and `/ventunoq_classification_drive`. Use the organizer's cleaned App Lab copy. App Lab **Run** does not start the Gazebo GUI.

### Proxy does not show /workshop/cmd_vel

Check the selected board, library, Router service, `arduino_proxy`, running sketch, exact topic and type, and the sketch Serial Monitor. Inspect:

```bash
docker logs --tail 30 ventunoq-arduino-ros-proxy
```

A subscription in the proxy log proves the route is registered; check the sketch is running and its command timeout has not expired.
