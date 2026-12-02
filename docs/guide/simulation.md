# Steps 4–10: Rover simulation with Edge Impulse

Now the real robot loop. A Gazebo simulation **runs on the VENTUNO Q**: a blue rover with a front camera, and a red `training_obstacle`. An Edge Impulse model on the board classifies every camera image as `clear` or `obstacle`. A safety controller forwards your drive commands to the rover **only while the path is clear**. Your laptop just draws the Gazebo view.

```mermaid
flowchart LR
  CAM["Gazebo camera<br/>(on the board)"] --> EI["Edge Impulse<br/>classifier"]
  EI -- "clear / obstacle" --> SC["Safety controller"]
  YOU["You: /arduino/cmd_vel"] --> SC
  SC -- "/model/vehicle_blue/cmd_vel" --> ROVER["Gazebo rover"]
```

## Step 4: Check the workshop workspace

The simulation, the Edge Impulse model, and the microcontroller bridge live in a ROS 2 workspace at `~/ros2_ws`. It comes from the [workshop repository](https://github.com/carrycooldude/Simulation-RoS2/tree/main/Ubuntu/ros2_ws/src). The installer in [Step 1](install-ros2.md) set it up (stage 11), or the organizers preloaded it.

### VENTUNO Q, Terminal A

Check whether it is there:

```bash
test -f ~/ros2_ws/install/setup.bash && echo "Workshop workspace found" || echo "Workshop workspace missing"
```

If it says **found**, go on to "Load the workspace" below.

If it says **missing**, the installer's stage 11 did not finish (or was skipped with `WORKSHOP=0`). Run the workshop setup on its own. One person per board runs this; it installs Gazebo and the workshop packages and builds the workspace, so it takes a while:

```bash
bash ~/Simulation-RoS2/Ubuntu/setup_workshop.sh
```

When it ends with "Workshop workspace is ready", log out (`exit`) and connect again with `ssh` so the new settings apply.

### Load the workspace

In Terminal A:

```bash
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
export ROS_DOMAIN_ID=<GROUP_ID>
export ROS_LOCALHOST_ONLY=0
export GZ_PARTITION=ventunoq_group<GROUP_ID>
```

`ROS_LOCALHOST_ONLY` may print a deprecation warning. `ROS_DOMAIN_ID` is for ROS discovery; `GZ_PARTITION` is for Gazebo Transport. They are separate, and both must match in every terminal of your group.

## Step 5: Start the Gazebo simulation on the VENTUNO Q

`~/run_ventunoq_sim.sh` starts headless Gazebo, the ROS-Gazebo bridges, the simulated camera, the Edge Impulse node, the safety controller, and the microcontroller bridge proxy.

### VENTUNO Q, Terminal A (one person per board)

Replace the IPs, then run:

```bash
export GZ_IP=<VENTUNO_Q_IP>
export GZ_RELAY=<LAPTOP_IP>
~/run_ventunoq_sim.sh
```

Leave the terminal open. Headless mode is expected on the board: physics, world state, and inference all run there. Only one simulation can run on a board, so if your team shares a board, only this person starts it.

Expected logs: the `diff_drive` world loads; the camera bridge is active; the Edge Impulse model loads with labels `clear` and `obstacle`; the safety controller says it forwards fresh commands only for clear scenes and applies velocity caps.

> [!WARNING]
> If the script exits or cannot load a model, stop and see [Troubleshooting](../troubleshooting.md). Do not repair packages during the workshop.

## Step 6: View the simulation on your laptop

Every laptop on the team can open its own view; each one points at the board. This needs the Gazebo viewer installed on the laptop beforehand: see [Install the Gazebo viewer](install-gazebo.md).

### Laptop terminal (the third window, not connected by SSH)

**Windows (PowerShell):**

```powershell
Set-Location "$env:USERPROFILE\gz-harmonic-gui"
$env:GZ_PARTITION = "ventunoq_group<GROUP_ID>"
$env:GZ_RELAY = "<VENTUNO_Q_IP>"
$env:GZ_IP = "<LAPTOP_IP>"
& "$env:USERPROFILE\.pixi\bin\pixi.exe" run gz sim -g
```

If you created the Gazebo folder as `C:\gz-harmonic-gui` (user folder with a space), use `Set-Location C:\gz-harmonic-gui` in the first line instead.

**macOS or Linux:**

```bash
export GZ_PARTITION=ventunoq_group<GROUP_ID>
export GZ_RELAY=<VENTUNO_Q_IP>
export GZ_IP=<LAPTOP_IP>
gz sim -g
```

For example, for group 1 with the board at `192.168.1.14` and the laptop at `192.168.1.24`: `GZ_PARTITION=ventunoq_group1`, `GZ_RELAY=192.168.1.14`, `GZ_IP=192.168.1.24`.

> [!IMPORTANT]
> Run the three settings and `gz sim -g` **in the same terminal window**, in that order. A new window, or `gz sim -g` typed on its own, starts without them: Gazebo then opens but stays empty, because it is looking for a simulation on your laptop instead of on the board. If that happens, close Gazebo and run all four lines again in one window.

`gz sim -g` starts the Gazebo window only; the simulation keeps running on the VENTUNO Q.

Expected: a window with the `diff_drive` world, ground, blue and green vehicles, and the red `training_obstacle`. Confirm the simulation clock (bottom right) advances.

**Check the connection without the window.** In the same terminal (with the three settings), this prints the board's simulation time once:

```bash
gz topic -e -t /world/diff_drive/stats -n 1
```

On Windows, run it through Pixi in the same PowerShell window: `pixi run gz topic -e -t /world/diff_drive/stats -n 1`.

Expected: a message with `sim_time` that is larger each time you run it. If it waits and prints nothing, the laptop cannot reach the board's simulation; see [Troubleshooting](../troubleshooting.md#gazebo-opens-but-the-world-is-missing).

> [!NOTE]
> **The simulation runs slower than real time.** The board renders the rover's camera in software and runs the Edge Impulse model at the same time, so Gazebo reports a real-time factor of about 0.25 (a quarter of real speed). Everything works, but the rover moves slowly and the Gazebo clock advances slower than a wall clock. In Step 9 the 3-second drive moves the rover only a short distance; that is expected.

> [!TIP]
> On Windows, if you downloaded the repository to your laptop, `.\scripts\Start-GazeboViewer.ps1 -VentunoQIp <VENTUNO_Q_IP> -LaptopIp <LAPTOP_IP> -Partition ventunoq_group<GROUP_ID>` does the same. If PowerShell refuses to run scripts, put `powershell -ExecutionPolicy Bypass -File` in front of it.

## Step 7: Check the ROS graph

### VENTUNO Q, Terminal B

```bash
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
export ROS_DOMAIN_ID=<GROUP_ID>
export ROS_LOCALHOST_ONLY=0
export GZ_PARTITION=ventunoq_group<GROUP_ID>
```

List nodes:

```bash
ros2 node list
```

Expected core nodes include `/ros_gz_bridge`, `/ros_gz_image`, `/edgeimpulse_detector`, and `/ventunoq_classification_drive`. `/arduino_proxy` is present when the RouterBridge proxy is active.

List topics:

```bash
ros2 topic list | grep -E 'cmd_vel|odometry|classification|camera'
```

Expected includes:

- `/edgeimpulse_detector/classification`
- `/arduino/cmd_vel`
- `/model/vehicle_blue/cmd_vel`
- `/model/vehicle_blue/odometry`
- `/workshop/cmd_vel` (only once the App Lab sketch is running and the proxy has registered it; it may be missing until [Step 11](routerbridge.md))

Inspect the controller:

```bash
ros2 node info /ventunoq_classification_drive
```

Expected subscribers: `/arduino/cmd_vel` and `/edgeimpulse_detector/classification`. Expected publisher: `/model/vehicle_blue/cmd_vel`.

That is the rover movement path. The controller limits motion to 0.25 m/s and 0.8 rad/s and forwards a command only when all three are true:

- the latest classification is less than 1 second old;
- `clear` scores at least 0.55 (if neither `clear` nor `obstacle` reaches 0.55, the state is unknown and motion is blocked);
- the command itself is less than 0.6 seconds old.

## Step 8: Read the classification

### VENTUNO Q, Terminal B

```bash
timeout --signal=INT 6s ros2 topic echo --once /edgeimpulse_detector/classification
```

Expected: results with `class_id` `clear` and `obstacle`, each with a score between 0 and 1. Scores change frame to frame.

When the simulation starts, the red `training_obstacle` is in the rover camera's view, so `obstacle` is expected to have the higher score now. That is correct: the rover must not move yet.

If no message arrives, check the simulation clock, camera topic, and detector log.

## Step 9: Clear the path and move the simulated rover

All commands in this step run in **VENTUNO Q, Terminal B**.

1. Move the obstacle out of the path:

    ```bash
    gz service -s /world/diff_drive/set_pose --reqtype gz.msgs.Pose --reptype gz.msgs.Boolean --timeout 1000 --req 'name: "training_obstacle" position { x: 3.5 y: 3.2 z: 0.3 }'
    ```

    Expected reply: `data: true`. The red box moves in the Gazebo window.

2. Wait about two seconds, then read the classification again:

    ```bash
    timeout --signal=INT 6s ros2 topic echo --once /edgeimpulse_detector/classification
    ```

    Continue only when `clear` scores at least 0.55. A representative message had `clear` 0.82 and `obstacle` 0.18. If `obstacle` is still high after several tries, move the box further away by repeating command 1 with `y: 8.0`, then check again.

3. Record the rover's position before moving. Note the value of `pose.pose.position.x`:

    ```bash
    timeout --signal=INT 5s ros2 topic echo --once /model/vehicle_blue/odometry
    ```

4. Drive forward slowly for three seconds:

    ```bash
    timeout --signal=INT 3s ros2 topic pub --rate 10 /arduino/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.15}, angular: {z: 0.0}}"
    ```

    The rover in the Gazebo window should roll forward. The timeout stops publishing after three seconds; exit code `124` is expected. The safety controller caps speed and stops forwarding stale commands.

5. Read the position again with the command from item 3. `pose.pose.position.x` should have increased by about 0.1 m. That is small because the simulation runs at about a quarter of real time (see the note in Step 6), so a 3-second drive is under 1 second of simulated driving.

6. Send an explicit stop:

    ```bash
    ros2 topic pub --once /arduino/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.0}}"
    ```

Optional: turn slowly, only while the classification is clear. Turning changes what the camera sees, so reset the rover afterwards as shown in Step 10.

```bash
timeout --signal=INT 2s ros2 topic pub --rate 10 /arduino/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.25}}"
```

## Step 10: Prove the obstacle gate

### VENTUNO Q, Terminal B

1. Put the rover back at its start position, facing forward. Do this if you drove or turned more than once, so the camera sees the obstacle where this step expects it:

    ```bash
    gz service -s /world/diff_drive/set_pose --reqtype gz.msgs.Pose --reptype gz.msgs.Boolean --timeout 1000 --req 'name: "vehicle_blue" position { x: 0.0 y: 2.0 z: 0.325 } orientation { w: 1.0 }'
    ```

    Expected reply: `data: true`. Odometry does not reset; it keeps counting from its last value. That is fine, because you only compare before and after.

2. Put the obstacle back into the camera's view, ahead and to the right of the rover:

    ```bash
    gz service -s /world/diff_drive/set_pose --reqtype gz.msgs.Pose --reptype gz.msgs.Boolean --timeout 1000 --req 'name: "training_obstacle" position { x: 3.5 y: 0.8 z: 0.3 }'
    ```

3. Read the classification until `obstacle` scores at least 0.55:

    ```bash
    timeout --signal=INT 6s ros2 topic echo --once /edgeimpulse_detector/classification
    ```

4. Record odometry `x`, send the same short drive command from Step 9 item 4, then record odometry `x` again. The rover should not advance; `x` should stay the same apart from tiny numerical drift.

5. Move the obstacle away again (Step 9 item 1), wait for `clear`, and repeat the drive. The rover moves again. The only thing that changed is what the camera sees.

> [!NOTE]
> This is a simulated teaching example, not a certified safety system.

---

Previous: [Step 3: App Lab and the Bridge](app-lab.md) · Next: [Step 11: IO control over ROS 2](routerbridge.md)
