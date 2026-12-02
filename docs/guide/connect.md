# Step 0: Connect to the VENTUNO Q (headless)

> [!NOTE]
> **There is no monitor, keyboard, or mouse on the board in this workshop.** You reach the board only from your laptop, the same way you would work on a real robot.

Plug the power adapter into the VENTUNO Q and wait about a minute for it to boot. Then choose **one** of the two options below. You need two terminals on the board (Terminal A and Terminal B), so connect from two terminal windows on your laptop. If your team shares a board, each person connects the same way.

| | Option A: SSH over the network | Option B: USB-C cable |
|---|---|---|
| Needs | Board and laptop on the same Wi-Fi/Ethernet | USB-C data cable and `adb` on the laptop |
| Best for | The whole workshop (recommended) | First setup, or when the network is not ready |
| Gazebo display (Step 6) | Works | Board still needs to join the network |

## Option A: SSH over Wi-Fi/Ethernet (recommended)

### Laptop terminal, in both Terminal A and Terminal B

```bash
ssh arduino@<VENTUNO_Q_IP>
```

If the facilitator gives you a board name instead of an IP, use `ssh arduino@<boardname>.local`.

The username is always `arduino`. The first time, SSH asks `Are you sure you want to continue connecting (yes/no)?`. Type `yes` and press Enter. Then type the board password. Characters do not appear as you type.

## Option B: over the USB-C cable

Connect the VENTUNO Q to the laptop with a USB-C **data** cable.

### Laptop terminal

Check that the laptop sees the board:

```bash
adb devices
```

Expected: one line ending in `device`. If it says `unauthorized` or nothing is listed, see [Troubleshooting](../troubleshooting.md#usb-adb-devices-lists-nothing-or-says-unauthorized).

Then carry SSH over the USB cable. This gives the same `arduino` login and prompt as Option A, and is the recommended way to use USB:

```bash
adb forward tcp:2222 tcp:22
ssh -p 2222 arduino@localhost
```

Run the `ssh` line in both Terminal A and Terminal B; the `adb forward` line is needed only once.

> [!WARNING]
> `adb shell` also opens a shell on the board, but it may log you in as `root` instead of `arduino`. The installer refuses to run as root, and files would end up in the wrong home folder. Use `adb shell` only to join Wi-Fi (below); for the workshop steps use SSH over USB as shown above.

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

Previous: [Install the Gazebo viewer](install-gazebo.md) · Next: [Step 1: Install ROS 2](install-ros2.md)
