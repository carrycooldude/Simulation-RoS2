# Simulation-RoS2 (Demo-RoS2)

Workshop App for "Creating robots with the Arduino VENTUNO Q and ROS 2" at ROSCon India 2026.

- `sketch/sketch.ino` runs on the microcontroller. It subscribes to the ROS 2 topic `/workshop/cmd_vel` through the Arduino ROS bridge library (`Arduino_RouterBridge_ROS`) and turns the built-in LED on while fresh, nonzero commands arrive (IO control over ROS 2).
- `python/main.py` is the App Lab starter; it does not start Gazebo or ROS 2.

Guide: https://carrycooldude.github.io/Simulation-RoS2/guide/routerbridge.html
