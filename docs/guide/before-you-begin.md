# Before you begin

## Ask the facilitator for

- The VENTUNO Q hostname or IP address (written below as `<VENTUNO_Q_IP>`).
- The board's SSH username and password.
- Your **group number** (written below as `<GROUP_ID>`). It keeps your group's ROS messages and Gazebo world separate from other groups on the same network.

Wherever this guide shows `<GROUP_ID>`, type your group number (for example `7`), **without** the angle brackets. Use the same number in every terminal and on the laptop. The same goes for `<VENTUNO_Q_IP>` and `<LAPTOP_IP>`.

> [!WARNING]
> If two groups use the same group number, one group's commands can move the other group's rover or turtle.

Keep the laptop and the board on the same network. Guest Wi-Fi may block device-to-device traffic.

## Laptop checklist

The facilitator prepares these before the session. Check they are present; do not install anything during the workshop.

- [ ] Windows PowerShell with the `ssh` command (built into Windows 10/11).
- [ ] Arduino App Lab, able to connect to the VENTUNO Q.
- [ ] Gazebo Harmonic (Gazebo Sim 8.x) in a Pixi project at `%USERPROFILE%\gz-harmonic-gui`, set up with the [official Gazebo Windows instructions](https://gazebosim.org/docs/harmonic/install_windows/).
- [ ] Windows Firewall allows Gazebo on the workshop network. If Windows shows a firewall prompt when Gazebo starts, choose **Allow** for private networks.
- [ ] A web browser (for the turtlesim display).
- [ ] Only for the USB-C option: Android SDK Platform-Tools (`adb`), from the [official download page](https://developer.android.com/tools/releases/platform-tools), with `adb` on the PATH.

To find your laptop IP (`<LAPTOP_IP>`), run `ipconfig` in PowerShell and use the **IPv4 Address** of the adapter connected to the workshop network.

## Terminals

You use three windows on the laptop:

| Window | What it is | Used for |
|---|---|---|
| **Terminal A** | PowerShell with an SSH session to the VENTUNO Q | Long-running programs: the installer, turtlesim, the simulation |
| **Terminal B** | A second PowerShell with its own SSH session to the VENTUNO Q | All ROS checks and movement commands |
| **Laptop PowerShell** | A third, plain PowerShell (no SSH) | The Gazebo display |

Each section of this guide names the window to use. Once a window shows a prompt like `arduino@...$`, you are on the VENTUNO Q and commands are Bash.

> [!TIP]
> PowerShell sets variables with `$env:NAME = "value"`. Bash on the VENTUNO Q uses `export NAME=value`. If you see "export is not recognized", you typed a board command into the laptop window.

## Words you need

| Word | Meaning |
|---|---|
| ROS 2 | Message system connecting robot programs |
| Node | One running ROS program |
| Topic | A named message stream, such as `/turtle1/cmd_vel` |
| Service | A request/response call, such as `/reset` |
| Twist | The ROS message used for a velocity command |
| Gazebo server | Computes the simulation and sensor data (runs on the board) |
| Gazebo GUI | Draws the simulation window (runs on the laptop) |
| Edge Impulse model | Classifier for each simulated camera image |
| RouterBridge | Link between the VENTUNO Q's Linux side and its microcontroller |
| MCU | The microcontroller that runs the Arduino sketch |

## Packages used in this workshop

- `ventunoq_workshop`: the Gazebo world, ROS-Gazebo launch, and safe rover controller.
- `edgeimpulse_ros`: runs the Edge Impulse model and publishes clear/obstacle classifications.
- `arduino_router_ros`: the VENTUNO Q Linux-side ROS proxy for Arduino Router RPC.
- `Arduino_RouterBridge_ROS`: the MCU sketch library used by the App Lab sketch.

The two command paths are deliberately separate: `/arduino/cmd_vel` goes to the ROS safety controller and the Gazebo rover; `/workshop/cmd_vel` goes through `arduino_router_ros` and RouterBridge to the MCU LED.

---

Next: [Step 0: Connect](connect.md)
