# Step 11: IO control over ROS 2

Control an IO pin of the board's microcontroller (MCU) from ROS 2. A ROS 2 topic on the Linux side reaches the Arduino sketch on the MCU through the Arduino ROS bridge, and the sketch drives an IO output: the built-in LED, so you can see it. This path is separate from the Gazebo rover.

```mermaid
flowchart LR
  PUB["ros2 topic pub<br/>/workshop/cmd_vel"] --> PX["arduino_router_ros proxy<br/>(Linux, Docker)"]
  PX -- "Arduino Router RPC" --> SK["sketch.ino on the MCU<br/>Arduino_RouterBridge_ROS"]
  SK --> LED["IO output<br/>(built-in LED)"]
```

## Run the sketch

In App Lab, open the workshop App **Simulation-RoS2** (see [Step 3](app-lab.md); import it there if it is missing) and click **Run**. If App Lab offers updates, skip them. Open the **Sketch Serial Monitor**. Expected lines:

```text
Subscribed to /workshop/cmd_vel
VENTUNO Q Arduino ROS drive subscriber ready
```

If it keeps printing `Waiting for the ROS 2 proxy`, the proxy container is not running; tell the facilitator.

## Check the proxy and drive the IO

### VENTUNO Q, Terminal B

Check the proxy logs:

```bash
docker logs --tail 20 ventunoq-arduino-ros-proxy
```

Expected: a subscription to `/workshop/cmd_vel` with type `geometry_msgs/msg/Twist`.

Send short nonzero commands to the sketch topic:

```bash
timeout --signal=INT 3s ros2 topic pub --rate 10 /workshop/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.15}, angular: {z: 0.0}}"
```

The built-in LED turns on while commands are fresh and nonzero, then turns off after the publisher stops or the sketch timeout expires. This verifies the App Lab sketch, `Arduino_RouterBridge_ROS`, and the RouterBridge proxy together.

> [!NOTE]
> The rover in Gazebo does not move during this step: the sketch listens on `/workshop/cmd_vel`, while the safety controller listens on `/arduino/cmd_vel`. The gated movement in Steps 9 and 10 goes from ROS to the safety controller on the Linux side.

---

Previous: [Steps 4–10: Rover simulation](simulation.md) · Next: [Step 12: Wrap-up](wrap-up.md)
