# Step 12: Stop and wrap up

## Stop everything

1. In Terminal B, send an explicit stop:

    ```bash
    ros2 topic pub --once /arduino/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.0}, angular: {z: 0.0}}"
    ```

2. Close the Gazebo GUI, or press `Ctrl+C` in its PowerShell window.
3. Press `Ctrl+C` in Terminal A (the simulation).
4. Leave the board powered on unless the facilitator says otherwise.

## What ran where, and what we did not prove

- The Gazebo server, the ROS 2 graph, the Edge Impulse model, and the safety controller all ran on the VENTUNO Q Linux processor. The laptop only drew the picture.
- The MCU ran the sketch and set an IO output (the built-in LED) from `/workshop/cmd_vel` messages.
- The detector log shows that the model loaded and produced results on the VENTUNO Q. It does not show which hardware executed the model. A `.eim` export can run on the CPU, and nothing in today's logs reports NPU use. To claim NPU acceleration you would need an NPU-capable export and runtime, plus a measurement such as inference time or NPU utilisation compared with a CPU-only run. Arduino's [NPU guide](https://docs.arduino.cc/tutorials/ventuno-q/npu-guide/) explains the options.

## You have completed the lab when

- [ ] ROS 2 is installed and the installer's talker/listener test passed.
- [ ] You drove turtlesim and saw its pose change (and, with the browser display, saw it move).
- [ ] Gazebo is visible on the laptop and its clock advances.
- [ ] The ROS simulation and model run on the VENTUNO Q.
- [ ] You can read the clear/obstacle classification.
- [ ] The simulated rover moves only on `clear`, and odometry changes.
- [ ] You controlled the MCU's IO (the built-in LED) from ROS 2.
- [ ] You can explain why the logs do not establish NPU use.

## Keep going

See [Resources](../resources.md) for the next tutorials: ROS 2 perception with real cameras and LiDAR on the VENTUNO Q, Edge Impulse model training, and the official ROS 2 tutorials.

---

Previous: [Step 11: IO control over ROS 2](routerbridge.md) · Back to [Home](../index.md)
