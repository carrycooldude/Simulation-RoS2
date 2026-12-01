# Manual ROS 2 installation

Install ROS 2 Jazzy on the VENTUNO Q by hand, one command at a time, instead of using the [one-command installer](guide/install-ros2.md). These are the same commands the installer runs. They come from Arduino's [Getting Started with ROS 2 on VENTUNO Q](https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/). Run them on the VENTUNO Q over SSH.

## 1. Update the system

```bash
sudo apt update && sudo apt upgrade
```

If the upgrade ends with an error mentioning `qcom-adreno-common1`, complete it with:

```bash
sudo apt --fix-broken install
sudo apt-get check
```

## 2. Align the ALSA packages

The board's Arduino repository can ship newer ALSA audio libraries than Ubuntu 24.04. ROS 2 Jazzy desktop needs the Ubuntu version, so pin and hold it:

```bash
sudo apt install libasound2t64=1.2.11-1ubuntu0.3 libasound2-data=1.2.11-1ubuntu0.3 libasound2-dev=1.2.11-1ubuntu0.3
sudo apt-mark hold libasound2t64 libasound2-data libasound2-dev
apt-mark showhold
```

If apt reports that version `1.2.11-1ubuntu0.3` was not found, run `apt-cache policy libasound2t64` and use the version listed for `ports.ubuntu.com` under `noble-updates`.

## 3. Set a UTF-8 locale

Check with `locale`. If it does not show `UTF-8`:

```bash
sudo apt update && sudo apt install locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
```

## 4. Add the ROS 2 repository

```bash
sudo apt install software-properties-common
sudo add-apt-repository universe
sudo apt update && sudo apt install curl -y
sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null
```

## 5. Install ROS 2, turtlesim, colcon and rosdep

```bash
sudo apt update
sudo apt upgrade
sudo apt install ros-jazzy-desktop ros-jazzy-turtlesim python3-colcon-common-extensions python3-rosdep
sudo rosdep init
rosdep update
```

## 6. Load ROS 2 in every terminal

```bash
echo "source /opt/ros/jazzy/setup.bash" >> ~/.bashrc
source ~/.bashrc
```

## 7. Optional: browser display

So GUI apps show in a web browser instead of a monitor (the installer sets this up as the `ros2-web-display` service):

```bash
sudo apt install tigervnc-standalone-server novnc websockify
Xtigervnc :99 -geometry 1024x768 -depth 24 -SecurityTypes None -localhost -rfbport 5999 -AlwaysShared -ac -nolisten tcp &
websockify --web /usr/share/novnc 6080 127.0.0.1:5999 &
```

Open `http://<board-ip>:6080/vnc.html`, click **Connect**, then start GUI apps with `export DISPLAY=:99`.

## 8. Verify

In one terminal:

```bash
ros2 run demo_nodes_cpp talker
```

In a second terminal:

```bash
ros2 run demo_nodes_cpp listener
```

Expected: `I heard: [Hello World: 1]`, and so on. Stop both with `Ctrl+C`.

---

Back to [Step 1: Install ROS 2](guide/install-ros2.md)
