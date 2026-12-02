# Install the Gazebo viewer on your laptop

The rover simulation runs on the VENTUNO Q. To **see** it, your laptop needs the Gazebo Harmonic viewer (the Gazebo GUI, version 8). That is the only robotics software the laptop needs: no ROS 2.

> [!IMPORTANT]
> **Install this before the workshop.** It is a large download, and on some systems it builds from source. Doing it on venue Wi-Fi during the session will not finish in time.

Follow the section for your laptop, then do the check at the end of it. These steps follow the official [Gazebo Harmonic install guides](https://gazebosim.org/docs/harmonic/install/), and the repository's `laptop-viewer` check runs exactly these commands on clean Windows, macOS and Ubuntu machines.

## Windows 10/11

Gazebo on Windows uses the [Pixi](https://pixi.sh/) package manager. Windows support in Gazebo is marked experimental, so do this early and check it works.

1. Install Pixi. Open **PowerShell** and run:

    ```powershell
    powershell -ExecutionPolicy ByPass -c "irm -useb https://pixi.sh/install.ps1 | iex"
    ```

    Then **close PowerShell and open a new one**, so `pixi` is on the PATH.

2. Create the Gazebo project folder (Step 6 uses this exact folder):

    ```powershell
    cd $env:USERPROFILE
    mkdir gz-harmonic-gui
    cd gz-harmonic-gui
    pixi init
    ```

3. Add Gazebo Harmonic (Gazebo Sim 8) to the project. This downloads and installs it, so it takes a while:

    ```powershell
    pixi add "gz-sim=8"
    ```

    Expected: `✔ Added gz-sim` with a version starting with `8.`.

4. Check it:

    ```powershell
    pixi run gz sim --versions
    ```

    Expected: a version starting with `8.`.

> [!NOTE]
> The folder path must not contain spaces. If your Windows user folder has a space in it (for example `C:\Users\Jane Doe`), create the folder as `C:\gz-harmonic-gui` instead, and use that path in Step 6.

The first time the viewer connects to the board, Windows Firewall may ask about Gazebo or `ruby`. Choose **Allow** for private networks.

## macOS

Gazebo on macOS uses [Homebrew](https://brew.sh/). Ready-made packages exist for macOS Sequoia on Apple Silicon (M1 and later); on other macOS versions Homebrew compiles Gazebo, which can take hours, so start early.

1. Install Homebrew if you do not have it, following [brew.sh](https://brew.sh/).
2. Install Gazebo Harmonic. Run all four lines in the **same Terminal window**:

    ```bash
    brew tap osrf/simulation
    brew trust osrf/simulation
    ulimit -n 4096
    brew install gz-harmonic
    ```

    - `brew trust` marks the Gazebo package source as trusted; Homebrew will not install from it otherwise.
    - `ulimit -n 4096` raises the number of files this Terminal window may have open at once. macOS often allows only 256, and the Gazebo install opens more, which otherwise fails with a "Too many open files" error. It only affects this window and does not change your system permanently.

3. Check it:

    ```bash
    gz sim --versions
    ```

    Expected: a version starting with `8.`.

## Ubuntu Linux (22.04 or 24.04)

1. Install Gazebo Harmonic from the Gazebo package repository:

    ```bash
    sudo apt-get update
    sudo apt-get install -y curl lsb-release gnupg
    sudo curl https://packages.osrfoundation.org/gazebo.gpg --output /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null
    sudo apt-get update
    sudo apt-get install -y gz-harmonic
    ```

2. Check it:

    ```bash
    gz sim --versions
    ```

    Expected: a version starting with `8.`.

Other Linux distributions: see the [Gazebo Harmonic install guides](https://gazebosim.org/docs/harmonic/install/).

## What you will run in the workshop

In [Step 6](simulation.md#step-6-view-the-simulation-on-your-laptop) you start only the viewer, pointed at the board, with `gz sim -g` (Windows: `pixi run gz sim -g` in the `gz-harmonic-gui` folder). The simulation itself keeps running on the VENTUNO Q. Use the same major version (Gazebo Harmonic, 8.x) as the board.

---

Previous: [Before you begin](before-you-begin.md) · Next: [Step 0: Connect](connect.md)
