# Resources and reference guide

Everything this workshop builds on, plus where to go next.

## ROS 2 command cheat sheet

The commands used in this workshop:

| Command | What it does |
|---|---|
| `source /opt/ros/jazzy/setup.bash` | Load ROS 2 into the current terminal |
| `export ROS_DOMAIN_ID=<GROUP_ID>` | Choose which ROS 2 network (domain) this terminal joins |
| `ros2 run <package> <node>` | Start a node, for example `ros2 run turtlesim turtlesim_node` |
| `ros2 node list` | Running nodes |
| `ros2 node info <node>` | A node's publishers, subscribers, and services |
| `ros2 topic list` | Active topics |
| `ros2 topic echo --once <topic>` | Print one message from a topic |
| `ros2 topic pub --rate 10 <topic> <type> "<data>"` | Publish messages, for example a Twist |
| `ros2 topic info <topic> --verbose` | Message type and who publishes/subscribes |
| `ros2 service call <service> <type> "<request>"` | Call a service, for example `/reset` |
| `ros2 launch <package> <file>` | Start several nodes from a launch file |
| `timeout --signal=INT 3s <command>` | Stop a command after 3 seconds (exit code 124 is normal) |
| `gz service -s <service> ...` | Call a Gazebo service, for example `set_pose` |

## Arduino VENTUNO Q

| Resource | Why read it |
|---|---|
| [VENTUNO Q User Manual](https://docs.arduino.cc/tutorials/ventuno-q/user-manual/) | Board overview; ADB, SSH and SBC access |
| [First setup](https://docs.arduino.cc/tutorials/ventuno-q/first-setup/) | First-time setup with Arduino App Lab |
| [Flashing a new image](https://docs.arduino.cc/tutorials/ventuno-q/flash-image/) | Restore or update the board's OS image |
| [Power specifications](https://docs.arduino.cc/tutorials/ventuno-q/power-specifications/) | Supply requirements and power budget |
| [Linux on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/linux-on-ventuno/) | The Ubuntu side of the board |
| [Getting Started with ROS 2](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/) | The tutorial our installer automates |
| [ROS 2 perception: RGB camera](https://docs.arduino.cc/tutorials/ventuno-q/ros2-perception-rgb-cam/) | Next step: a real camera in ROS 2 |
| [ROS 2 perception: RGB-D camera](https://docs.arduino.cc/tutorials/ventuno-q/ros2-perception-rgbd-cam/) | Depth camera in ROS 2 |
| [ROS 2 perception: LiDAR](https://docs.arduino.cc/tutorials/ventuno-q/ros2-perception-lidar/) | LiDAR in ROS 2 |
| [Bridge and RPC library](https://docs.arduino.cc/tutorials/ventuno-q/bridge/) | How Linux and the MCU talk (the basis of RouterBridge) |
| [MCU examples](https://docs.arduino.cc/tutorials/ventuno-q/mcu-examples/) | More sketches for the microcontroller |
| [Edge Impulse on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/edge-impulse/) | Train and deploy your own model |
| [NPU guide](https://docs.arduino.cc/tutorials/ventuno-q/npu-guide/) | What the NPU is and how to run models on it |
| [Robotics SDK](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-sdk/) | Qualcomm robotics pipelines on the board |

## ROS 2 Jazzy

| Resource | Why read it |
|---|---|
| [ROS 2 Jazzy documentation](https://docs.ros.org/en/jazzy/index.html) | Home of the official docs |
| [Install on Ubuntu (deb packages)](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) | The official install procedure |
| [Beginner CLI tutorials](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools.html) | Turtlesim, nodes, topics, services, step by step |
| [Understanding topics](https://docs.ros.org/en/jazzy/Tutorials/Beginner-CLI-Tools/Understanding-ROS2-Topics/Understanding-ROS2-Topics.html) | What you used to drive the turtle and the rover |
| [Writing a publisher and subscriber (Python)](https://docs.ros.org/en/jazzy/Tutorials/Beginner-Client-Libraries/Writing-A-Simple-Py-Publisher-And-Subscriber.html) | Write your first node |
| [Domain ID](https://docs.ros.org/en/jazzy/Concepts/Intermediate/About-Domain-ID.html) | Why each group uses its own `ROS_DOMAIN_ID` |

## Gazebo

| Resource | Why read it |
|---|---|
| [Gazebo Harmonic documentation](https://gazebosim.org/docs/harmonic/getstarted/) | Getting started with Gazebo Sim 8 |
| [Install Gazebo Harmonic on Ubuntu](https://gazebosim.org/docs/harmonic/install_ubuntu/) | Board-side install |
| [Install Gazebo Harmonic on Windows](https://gazebosim.org/docs/harmonic/install_windows/) | Laptop GUI install |
| [ROS 2 integration (ros_gz)](https://gazebosim.org/docs/harmonic/ros2_integration/) | The bridges between Gazebo and ROS 2 |

## Edge Impulse

| Resource | Why read it |
|---|---|
| [Edge Impulse documentation](https://docs.edgeimpulse.com/) | Train, test, and deploy models |
| [edgeimpulse-ros](https://github.com/edgeimpulse/edgeimpulse-ros) | The ROS 2 node used in this workshop |

## Arduino RouterBridge

| Resource | Why read it |
|---|---|
| [arduino_router_ros](https://github.com/arduino/arduino_router_ros) | Linux-side ROS 2 proxy |
| [Arduino_RouterBridge_ROS](https://github.com/arduino-libraries/Arduino_RouterBridge_ROS) | MCU sketch library |
| [arduino-router-bridge-py](https://github.com/arduino/arduino-router-bridge-py) | Python SDK for the Router bridge |

## This repository

| File | What it is |
|---|---|
| [Ubuntu/install_ros2_jazzy.sh](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/install_ros2_jazzy.sh) | One-command ROS 2 installer |
| [Ubuntu/setup_workshop.sh](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/setup_workshop.sh) | Builds the workshop workspace from GitHub on a board that is not preloaded |
| [Ubuntu/run_ventunoq_sim.sh](https://github.com/carrycooldude/Simulation-RoS2/blob/main/Ubuntu/run_ventunoq_sim.sh) | Starts the simulation, detector, controller, and proxy |
| [Ubuntu/ros2_ws/src](https://github.com/carrycooldude/Simulation-RoS2/tree/main/Ubuntu/ros2_ws/src) | ROS 2 workspace: world, launch, safety controller |
| [AppLab/Demo-RoS2](https://github.com/carrycooldude/Simulation-RoS2/tree/main/AppLab/Demo-RoS2) | App Lab project and MCU sketch |
| [AppLab/Demo-RoS2.zip](https://github.com/carrycooldude/Simulation-RoS2/raw/main/AppLab/Demo-RoS2.zip) | The same App, ready to import into App Lab |
| [models](https://github.com/carrycooldude/Simulation-RoS2/tree/main/models) | Edge Impulse `.eim` exports |
| [scripts/Start-GazeboViewer.ps1](https://github.com/carrycooldude/Simulation-RoS2/blob/main/scripts/Start-GazeboViewer.ps1) | Windows Gazebo viewer launcher |

## Related projects

ROS 2 projects built on the Arduino VENTUNO Q:

| Project | What it is | ROS 2 | Links |
|---|---|---|---|
| Follow-Me Tracking on Arduino VENTUNO Q | Real-time person tracking (colour + depth) that drives a robot to follow a target, in simulation | Jazzy | [Project Hub](https://projecthub.arduino.cc/hangshen204652/follow-me-tracking-on-arduino-ventuno-q-e37bda) · [Code](https://github.com/qualcomm-qrb-ros/qrb_ros_samples/tree/main/robotics/simulation_follow_me) |
| Face Recognition on Arduino VENTUNO Q | Face detection on the NPU, recognition on the CPU | Jazzy | [Project Hub](https://projecthub.arduino.cc/hangshen204652/face-recognition-on-arduino-ventuno-q-5d2516) · [Code](https://github.com/qualcomm-qrb-ros/qrb_ros_samples/tree/main/ai_vision/sample_face_recognition) |
| VENTUNO Q Integration with JetArm | Hiwonder JetArm robot arm with face tracking and voice control, through ROS 2 and Arduino App Lab | Jazzy | [Project Hub](https://projecthub.arduino.cc/rmite/ventuno-q-integration-with-jetarm-85baa9) · [Code](https://github.com/robby-proj/jetarm-ventunoq) |
| Qualcomm QRB ROS samples | Qualcomm's collection of ROS 2 sample packages for robotics and AI vision | Jazzy (moving to Lyrical) | [GitHub](https://github.com/qualcomm-qrb-ros/qrb_ros_samples) |

Further reading: [Building smarter AMRs with the Arduino VENTUNO Q](https://www.wevolver.com/article/building-smarter-amrs-with-the-arduino-ventuno-q-board) (Wevolver), on designing mobile robots with ROS 2 on the board's Linux side and motor control on the microcontroller.
