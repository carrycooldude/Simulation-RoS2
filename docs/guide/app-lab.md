# Step 3: Inspect the Demo-RoS2 sketch in App Lab

The VENTUNO Q has two processors: a Linux processor that runs ROS 2, and a microcontroller (MCU) that runs Arduino sketches. In this step you look at the sketch that lets the MCU receive ROS 2 messages.

Open Arduino App Lab, connect to the VENTUNO Q, and open **Demo-RoS2**.

1. Expand **Sketch libraries** and confirm `Arduino_RouterBridge_ROS` is listed.
2. Expand **sketch** and open `sketch.ino`.
3. Find `/workshop/cmd_vel` in the subscription.
4. Find the LED code: the LED is on only while a recent nonzero command has been received.
5. Note the command timeout (`COMMAND_TIMEOUT_MS`).

This sketch runs on the MCU. It demonstrates ROS message reception through RouterBridge and shows it with the onboard LED. It is not a motor driver. You will run it in [Step 11](routerbridge.md).

> [!NOTE]
> If you see a file named `vision_to_cmd_vel.py` in the App Lab project, ignore it; it is an older example and is not used today. App Lab **Run** starts the app on the VENTUNO Q only. It does not open the Gazebo window on your laptop.

If you are not asked to upload the sketch, leave the prepared board image unchanged and continue.

The sketch source is also on GitHub: [AppLab/Demo-RoS2/sketch/sketch.ino](https://github.com/carrycooldude/Simulation-RoS2/blob/main/AppLab/Demo-RoS2/sketch/sketch.ino).

---

Previous: [Step 2: Turtlesim](turtlesim.md) · Next: [Steps 4–10: Rover simulation](simulation.md)
