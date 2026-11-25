# App Lab source snapshot

This directory is the full source snapshot exported from the `Demo-RoS2` App Lab workspace, including `app.yaml`, the Python app entry point, the Arduino sketch and sketch library manifest, and the top-level Python demo node.

## How the pieces fit

- `python/main.py` is the App Lab `App.run()` starter. It does not start Gazebo or ROS 2.
- `sketch/sketch.ino` uses `Arduino_RouterBridge_ROS`, subscribes to `/workshop/cmd_vel`, and flashes the MCU LED for a fresh non-zero command. It is a separate bridge exercise, not the simulated rover's motor controller.
- `vision_to_cmd_vel.py` is a legacy node that listens for `vision_msgs/Detection2DArray` on `/edgeimpulse_detector/detections`. The running workshop graph observed `vision_msgs/Classification` on `/edgeimpulse_detector/classification`; this legacy file is not the active controller for that graph.
- The active Gazebo safety controller and launch/world packages run from the VENTUNO Q ROS 2 workspace and are distinct from App Lab's `App.run()` loop.

Use the participant workbook to install/start the board-side stack. Do not infer that pressing App Lab **Run** starts the Gazebosim server or the Windows GUI.
