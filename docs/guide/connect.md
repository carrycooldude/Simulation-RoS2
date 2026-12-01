# Step 0: Connect to the VENTUNO Q (headless)

> [!NOTE]
> **There is no monitor, keyboard, or mouse on the board in this workshop.** You reach the board only from your laptop, the same way you would work on a real robot.

Plug the power adapter into the VENTUNO Q and wait about a minute for it to boot. Then choose **one** of the two options below. You need two terminals on the board (Terminal A and Terminal B), so connect from two PowerShell windows.

| | Option A: SSH over the network | Option B: USB-C cable |
|---|---|---|
| Needs | Board and laptop on the same Wi-Fi/Ethernet | USB-C data cable and `adb` on the laptop |
| Best for | The whole workshop (recommended) | First setup, or when the network is not ready |
| Gazebo display (Step 6) | Works | Board still needs to join the network |

## Option A: SSH over Wi-Fi/Ethernet (recommended)

### Laptop PowerShell, in both Terminal A and Terminal B

```powershell
ssh arduino@<VENTUNO_Q_IP>
```

If the facilitator gives you a board name instead of an IP, use `ssh arduino@<boardname>.local`.

The first time, SSH asks `Are you sure you want to continue connecting (yes/no)?`. Type `yes` and press Enter. Then type the board password. Characters do not appear as you type.

## Option B: over the USB-C cable

Connect the VENTUNO Q to the laptop with a USB-C **data** cable.

### Laptop PowerShell

Check that the laptop sees the board:

```powershell
adb devices
```

Expected: one line ending in `device`. If it says `unauthorized` or nothing is listed, see [Troubleshooting](../troubleshooting.md#usb-adb-devices-lists-nothing-or-says-unauthorized).

Then **either** open a direct shell on the board:

```powershell
adb shell
```

**or** carry SSH over the USB cable, which gives the same login and prompt as Option A:

```powershell
adb forward tcp:2222 tcp:22
ssh -p 2222 arduino@localhost
```

Run the `ssh` line in both Terminal A and Terminal B; the `adb forward` line is needed only once.

> [!TIP]
> To see the turtlesim browser display over USB too, also forward its port with `adb forward tcp:6080 tcp:6080`, then open `http://localhost:6080` on the laptop.

> [!NOTE]
> The USB cable carries your terminal, but the board still needs a network: Step 1 downloads ROS 2 from the internet, and from Step 6 the Gazebo display needs the board and laptop on the same network. If the board is not on Wi-Fi yet, join it from the USB shell with `sudo nmtui` (**Activate a connection**, pick the workshop network), then note its address with `hostname -I`.

## Check the board

### VENTUNO Q, Terminal A

```bash
hostname
uname -m
lsb_release -ds
```

Expected: the instructor's hostname, `aarch64`, `Ubuntu 24.04...`.

The board IP for later steps (`<VENTUNO_Q_IP>`) is the address you used in the `ssh` command. If you connected by hostname or USB, `hostname -I` prints it.

---

Previous: [Before you begin](before-you-begin.md) · Next: [Step 1: Install ROS 2](install-ros2.md)
