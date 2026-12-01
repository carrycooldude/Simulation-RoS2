# Step 3: Inspect the workshop sketch in App Lab

The VENTUNO Q has two processors: a Linux processor that runs ROS 2, and a microcontroller (MCU) that runs Arduino sketches. In this step you look at the sketch that lets the MCU receive ROS 2 messages.

> [!IMPORTANT]
> If App Lab says updates are available for App Lab or the board, **skip them**. Updating takes a long time during the session.

## Open the workshop App

Open Arduino App Lab and connect to your VENTUNO Q. Select **Apps** in the left sidebar and open the workshop App, named **Simulation-RoS2** (its project folder is `Demo-RoS2`).

If it is not in the list, import it (next section).

## If the App is missing: import it

1. On your laptop, download [`Demo-RoS2.zip`](https://github.com/carrycooldude/Simulation-RoS2/raw/main/AppLab/Demo-RoS2.zip) from the workshop repository. Do not unzip it.
2. In App Lab, select **Apps** in the left sidebar.
3. Click **Create new App +** in the top-right corner and select **Import or install App**.
4. Drag `Demo-RoS2.zip` into the import area, or select **Import from computer** and choose the file.
5. Select **Open**. The App appears in **Apps** with its sketch and libraries.

The steps follow Arduino's [Manage Apps](https://docs.arduino.cc/software/app-lab/apps/manage-apps/) guide. If App Lab says **This App is invalid**, check that you selected the downloaded `.zip` file and not an unzipped folder.

## Look at the sketch

1. Expand **Sketch libraries** and confirm `Arduino_RouterBridge_ROS` is listed.
2. Expand **sketch** and open `sketch.ino`.
3. Find `/workshop/cmd_vel` in the subscription.
4. Find the IO code: the built-in LED is on only while a recent nonzero command has been received.
5. Note the command timeout (`COMMAND_TIMEOUT_MS`).

This sketch runs on the MCU. It receives ROS 2 messages through the Arduino ROS bridge and drives an IO output, the built-in LED. It is not a motor driver. You will run it in [Step 11](routerbridge.md).

> [!NOTE]
> App Lab **Run** starts the App on the VENTUNO Q only. It does not open the Gazebo window on your laptop. If you see a file named `vision_to_cmd_vel.py` in the App, ignore it: it is an older example and is not used today.

The sketch source is also on GitHub: [AppLab/Demo-RoS2/sketch/sketch.ino](https://github.com/carrycooldude/Simulation-RoS2/blob/main/AppLab/Demo-RoS2/sketch/sketch.ino).

---

Previous: [Step 2: Turtlesim](turtlesim.md) · Next: [Steps 4–10: Rover simulation](simulation.md)
