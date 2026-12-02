# Step 2: Turtlesim over SSH

turtlesim is ROS 2's classic first example: a turtle on a 2D canvas that moves when you publish velocity commands to a topic. It normally opens a window on a monitor. The board has no monitor, so you watch the turtle in one of two ways:

| | Browser display (recommended) | Terminal only |
|---|---|---|
| How you see the turtle | In your web browser at `http://<VENTUNO_Q_IP>:6080` | By reading its `/turtle1/pose` topic |
| Set in Terminal A | `export DISPLAY=:99` | `export QT_QPA_PLATFORM=offscreen` |
| Needs | Stage 9/11 of the installer (on by default) | Nothing extra |

## Start turtlesim

If your team shares a board, one person starts turtlesim in Terminal A; everyone can open the browser display and drive the turtle from their own Terminal B.

### Open the browser display (laptop browser)

The installer (stage 9/11) starts a virtual screen on the board, display `:99`, and serves it to your web browser on port **6080**. Open it in any browser on your laptop:

| How you connect to the board | Open this address |
|---|---|
| Wi-Fi/Ethernet, by IP address | `http://<VENTUNO_Q_IP>:6080`, for example `http://192.168.1.14:6080` |
| Wi-Fi/Ethernet, by board name | `http://<boardname>.local:6080`, for example `http://Arduino01.local:6080` |
| USB-C cable | First run `adb forward tcp:6080 tcp:6080` in a laptop terminal, then open `http://localhost:6080` |

The installer also prints your board's exact address at the end ("Browser display: http://…:6080"). To find it again, run `hostname -I` on the board and use the first address.

What you see:

- The page connects by itself. If it shows a **Connect** button instead, click it.
- Until a program opens a window, the screen is **black**. That is normal.
- When you start turtlesim with `DISPLAY=:99` (below), its window appears in the top-left corner of the page.
- Keep the tab open. Everyone on your team can open the same address and watch the same screen.

### VENTUNO Q, Terminal A

Browser display:

```bash
export ROS_DOMAIN_ID=<GROUP_ID>
export DISPLAY=:99
ros2 run turtlesim turtlesim_node
```

Or, terminal only:

```bash
export ROS_DOMAIN_ID=<GROUP_ID>
export QT_QPA_PLATFORM=offscreen
ros2 run turtlesim turtlesim_node
```

`DISPLAY=:99` sends the window to the browser display. `QT_QPA_PLATFORM=offscreen` draws it into memory instead. Without either, turtlesim fails over SSH because there is no screen to open.

Expected in the terminal:

```text
[INFO] [turtlesim]: Starting turtlesim with node name /turtlesim
[INFO] [turtlesim]: Spawning turtle [turtle1] at x=[5.544445], y=[5.544445], theta=[0.000000]
```

With the browser display, the turtlesim window appears in your browser tab, with the turtle in the middle. Leave it running. After you drive it in a circle (item 3 below), it looks like this, captured from a VENTUNO Q's browser display:

![Turtlesim in the VENTUNO Q browser display after a circle command](../assets/turtlesim/browser-display.png)

## Drive the turtle

### VENTUNO Q, Terminal B

Use the same group number:

```bash
export ROS_DOMAIN_ID=<GROUP_ID>
```

1. See the ROS graph:

    ```bash
    ros2 node list
    ros2 topic list
    ```

    Expected: `/turtlesim`, and topics including `/turtle1/cmd_vel` and `/turtle1/pose`.

2. Read where the turtle is:

    ```bash
    ros2 topic echo --once /turtle1/pose
    ```

    Expected: `x` and `y` about `5.54`, `theta` `0.0`.

3. Drive the turtle in a circle for three seconds:

    ```bash
    timeout --signal=INT 3s ros2 topic pub --rate 1 /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0}, angular: {z: 1.8}}"
    ```

    Exit code `124` is expected when `timeout` stops the publisher.

    ![Turtle driving a circle](../assets/turtlesim/01-circle.gif)

4. Read the pose again with the command from item 2. `x`, `y`, and `theta` have changed: the turtle moved, whether or not you can see it.

5. Put the turtle back with a ROS **service** call, then confirm the pose is about `5.54, 5.54` again:

    ```bash
    ros2 service call /reset std_srvs/srv/Empty {}
    ros2 topic echo --once /turtle1/pose
    ```

6. See what the node offers:

    ```bash
    ros2 node info /turtlesim
    ```

    It subscribes to `/turtle1/cmd_vel` (`geometry_msgs/msg/Twist`) and publishes `/turtle1/pose`. You will use the same Twist message to drive the simulated rover in [Step 9](simulation.md#step-9-clear-the-path-and-move-the-simulated-rover).

## More things to try

Run these in Terminal B while turtlesim runs in Terminal A. They are most fun with the browser display. Press `Ctrl+C` to stop an example, and `ros2 service call /reset std_srvs/srv/Empty {}` to start over.

### Square

A built-in demo node that drives a square:

```bash
ros2 run turtlesim draw_square
```

![Turtle driving a square](../assets/turtlesim/02-square.gif)

### Pen colour and width

Call a service to change the pen, then drive the turtle again:

```bash
ros2 service call /turtle1/set_pen turtlesim/srv/SetPen "{r: 255, g: 120, b: 0, width: 8, 'off': 0}"
```

![Turtle drawing with an orange pen](../assets/turtlesim/03-pen.gif)

### Teleport: draw a star

Jump the turtle to exact positions. It draws a line on each jump:

```bash
for p in "7.6 2.5" "2.0 6.8" "9.0 6.8" "3.4 2.5" "5.5 9.0"; do
  set -- $p
  ros2 service call /turtle1/teleport_absolute turtlesim/srv/TeleportAbsolute "{x: $1, y: $2, theta: 0.0}"
done
```

![Turtle teleporting to draw a star](../assets/turtlesim/04-teleport-star.gif)

### Two turtles

Spawn a second turtle and drive both:

```bash
ros2 service call /spawn turtlesim/srv/Spawn "{x: 3.0, y: 5.5, theta: 0.0, name: 'turtle2'}"
ros2 topic pub --rate 1 /turtle1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 2.0}, angular: {z: 1.8}}" &
ros2 topic pub --rate 1 /turtle2/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 1.5}, angular: {z: -1.2}}"
```

Press `Ctrl+C`, then run `kill %1` to stop the first publisher too.

![Two turtles driving](../assets/turtlesim/05-spawn.gif)

### Mimic

`turtle2` copies every move of `turtle1`, by remapping topics:

```bash
ros2 service call /spawn turtlesim/srv/Spawn "{x: 5.5, y: 2.0, theta: 0.0, name: 'turtle2'}"
ros2 run turtlesim mimic --ros-args -r input/pose:=turtle1/pose -r output/cmd_vel:=turtle2/cmd_vel
```

Mimic keeps running in Terminal B, so open a third SSH session to the board (Terminal C, same `ssh` command as Step 0), run `export ROS_DOMAIN_ID=<GROUP_ID>`, and drive `turtle1` there with the circle command.

![turtle2 mimicking turtle1](../assets/turtlesim/06-mimic.gif)

### Clear and reset

```bash
ros2 service call /clear std_srvs/srv/Empty {}
ros2 service call /reset std_srvs/srv/Empty {}
```

`/clear` erases the drawing; `/reset` also puts the turtle back at the start.

![Clearing and resetting the canvas](../assets/turtlesim/07-clear-reset.gif)

### Keyboard control

Drive the turtle with the arrow keys (works over SSH):

```bash
ros2 run turtlesim turtle_teleop_key
```

## Finish

Stop turtlesim with `Ctrl+C` in Terminal A before continuing; Terminal A is needed for the rover simulation.

---

Previous: [Step 1: Install ROS 2](install-ros2.md) · Next: [Step 3: App Lab and the Bridge](app-lab.md)
