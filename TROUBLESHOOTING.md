# Troubleshooting

First identify where the failing process runs. Execute commands only in the named terminal.

## USB: adb devices lists nothing or says unauthorized
Use a USB-C data cable (some cables are charge-only) and try another laptop port. Confirm adb is installed (adb version). If the board shows as unauthorized, unplug and reconnect, then accept any prompt; run adb kill-server and adb devices again. If ssh -p 2222 arduino@localhost is refused, run adb forward tcp:2222 tcp:22 again; the forward ends when the cable is unplugged.

## Install script stops with ERROR
Read the last lines on screen; the script names the problem. The full log is ~/ros2_install.log. After fixing the cause, run the same command again: finished stages are skipped.
- "No internet/DNS on the board": join Wi-Fi with sudo nmtui, check with ping -c 3 packages.ros.org, then rerun.
- "Run this script as the normal user": do not prefix it with sudo.
- An apt error mentioning qcom-adreno-common1: the script already retries with sudo apt --fix-broken install. If it still fails, run that command by hand, then sudo apt-get check, then rerun.
- "unmet dependencies ... libasound2-dev": the ALSA packages are newer than ROS 2 Jazzy expects. Rerun the script; stage 3/8 aligns and holds them. See Aligning the ALSA Packages in Arduino's ROS 2 tutorial.
- "Could not get lock /var/lib/dpkg/lock": another update is running in the background. Wait a few minutes and rerun.

## ros2: command not found
The current terminal was opened before installation. Run source ~/.bashrc, or source /opt/ros/jazzy/setup.bash, then printenv ROS_DISTRO should print jazzy.

## turtlesim: could not connect to display / Qt platform plugin error
There is no display over SSH. In the turtlesim terminal run export QT_QPA_PLATFORM=offscreen, then start ros2 run turtlesim turtlesim_node again.

## turtlesim: ros2 topic list does not show /turtle1/pose
Terminal A and Terminal B must use the same ROS_DOMAIN_ID. Run export ROS_DOMAIN_ID=<GROUP_ID> in both, and check turtlesim is still running in Terminal A. A turtle that moves without your commands means another group shares your domain number.

## PowerShell: export is not recognized
PowerShell uses assignments:

```powershell
$env:GZ_PARTITION = "ventunoq_group<GROUP_ID>"
$env:GZ_RELAY = "<VENTUNO_Q_IP>"
$env:GZ_IP = "<LAPTOP_IP>"
```

Bash export belongs in the VQ terminal.

## Bash: Set-Location is not recognized
That is PowerShell syntax. On VENTUNO Q use:

```bash
cd ~/ros2_ws
export GZ_PARTITION=ventunoq_group<GROUP_ID>
```

## Gazebo opens but the world is missing
Check the VQ server terminal remains open; GZ_PARTITION matches on both sides; laptop GZ_RELAY is the VQ IP; VQ GZ_RELAY is the laptop IP; GZ_IP is each machine's own LAN IP; the network allows peer discovery; and the GUI was launched from the correct Pixi environment.

The server runs on the VQ. gz sim -g starts the laptop GUI client only.

## DynamicFactory cannot parse a gz-msgs descriptor
Likely mixed Gazebo/protobuf/plugin installations. Close the GUI and run it only from the Gazebo Harmonic Pixi environment. Keep all packages in the same environment and confirm Gazebo Sim 8.x. Windows Gazebo support is experimental.

## Gazebo clock is paused
On the VQ:

```bash
export GZ_PARTITION=ventunoq_group<GROUP_ID>
gz service -s /world/diff_drive/control --reqtype gz.msgs.WorldControl --reptype gz.msgs.Boolean --timeout 1000 --req 'pause: false'
gz topic -e -t /stats -n 1
```

Expected: paused is false and iterations advance.

## ROS topics appear unpublished
On a new VQ shell:

```bash
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
export ROS_DOMAIN_ID=<GROUP_ID>
export ROS_LOCALHOST_ONLY=0
ros2 node list
ros2 topic list | grep -E 'cmd_vel|odometry|classification'
```

If only /arduino_proxy appears, the Gazebo launch is not running or the shell cannot see the graph. Check Terminal A and source both environments.

## No classification message
Check simulation clock; simulated camera topic; /edgeimpulse_detector node; detector's configured image topic; model file/read permission; detector logs for model-load success; and matching ROS_DOMAIN_ID/workspace. The prepared labels are clear and obstacle.

## Command publishes but rover/odometry does not change
Inspect:

```bash
ros2 node info /ventunoq_classification_drive
ros2 topic info /arduino/cmd_vel --verbose
ros2 topic info /model/vehicle_blue/cmd_vel --verbose
```

Motion input is /arduino/cmd_vel, not /workshop/cmd_vel. The classifier must currently report clear, the controller must run, and the world must be unpaused. Compare odometry before and after a short command.

## Classification says obstacle
This is the intended gate. Move training_obstacle using WORKSHOP.md Step 9 item 1, wait for a fresh clear result (clear at least 0.55), then try a short command. If the rover was driven or turned several times, reset it with Step 10 item 1 first.

## App Lab starts the wrong Python node
Stop the App Lab app. The current Demo-RoS2 project contains legacy vision_to_cmd_vel.py expecting /edgeimpulse_detector/detections. The verified graph uses /edgeimpulse_detector/classification and /ventunoq_classification_drive. Use the organizer's cleaned App Lab copy. App Lab Run does not start Gazebo GUI.

## Proxy does not show /workshop/cmd_vel
Check selected board, library, Router service, arduino_proxy, running sketch, exact topic/type, and sketch Serial Monitor. Inspect:

```bash
docker logs --tail 30 ventunoq-arduino-ros-proxy
```

A proxy log subscription proves the route is registered; check the sketch is running and its command freshness timeout has not expired.

## timeout exits with status 124
Expected when timeout stops the timed publisher. It does not by itself indicate a ROS failure. Check odometry/classification after the command.

## Could not determine topic type after it previously worked
Server/bridge may have stopped or the CLI shell may use another domain. Re-source ROS/workspace, set ROS_DOMAIN_ID=<GROUP_ID>, and inspect ros2 node list first.

## Another group's nodes or rover appear in my graph
Two groups are using the same ROS_DOMAIN_ID or GZ_PARTITION. Stop publishing, confirm your group number with the facilitator, set both values in every terminal and on the laptop, then restart ~/run_ventunoq_sim.sh. The script recreates the RouterBridge proxy container when its domain changes.
