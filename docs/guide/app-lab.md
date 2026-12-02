# Step 3: App Lab and the Bridge

The VENTUNO Q has two processors: a Linux processor (the MPU) that runs Python and ROS 2, and a microcontroller (the MCU) that runs Arduino sketches. The **Bridge** connects them. In this step you first send a message across the Bridge yourself, then look at the workshop sketch that uses the same Bridge to receive ROS 2 messages.

> [!IMPORTANT]
> If App Lab says updates are available for App Lab or the board, **skip them**. Updating takes a long time during the session.

## Bridge demo: send a message from Linux to the MCU

Python on the MPU sends `"Hello world"` across the Bridge every 2 seconds; the sketch on the MCU receives it and prints it.

### Create the App

1. In App Lab, select **Apps** in the left sidebar.
2. Click **Create new App +** in the top-right corner and select **Create new App**.
3. Name it `Bridge Message` and click **Create new**.

### `python/main.py`: Python side (MPU)

Open `python/main.py` and replace its contents with:

```python
from arduino.app_utils import *
import time

def loop():
    message = "Hello world"

    # Python (MPU) prints this locally to the console
    print(f"MPU sending \"{message}\"")

    # Send the string over the bridge to the Arduino
    Bridge.call("receive_message", message)

    time.sleep(2)

App.run(user_loop=loop)
```

### `sketch/sketch.ino`: Arduino side (MCU)

Open `sketch/sketch.ino` and replace its contents with:

```cpp
#include <Arduino_RouterBridge.h>

// This function receives the message from Python
void receive_message(String msg) {
  // MCU prints this back to the shared console
  Monitor.print("MCU says: ");
  Monitor.println(msg);
}

void setup() {
  Bridge.begin();
  Monitor.begin(); // Turns on the shared console connection

  Bridge.provide_safe("receive_message", receive_message);
}

void loop() {}
```

`Arduino_RouterBridge` is preinstalled on the board, so there is nothing to add under **Sketch libraries**.

### Run it

1. Click **Run** in the top-right corner. App Lab builds the App and starts it on the board; the **Console** at the bottom shows the **App launch** tab first.
2. When it has started, open the **Python** tab. Expected, every 2 seconds:

    ```text
    MPU sending "Hello world"
    ```

3. Open the **Serial Monitor** tab. Expected, every 2 seconds:

    ```text
    MCU says: Hello world
    ```

4. Try it: change `message` in `main.py`, click **Run** again, and watch the new text arrive on the MCU.
5. Click **Stop** when you are done. Only one App runs at a time, and you will run the workshop App in Step 11.

### How it works

1. **Python builds a message**: the string `"Hello world"` on the MPU (Linux) side.
2. **Python prints it locally**: `print()` shows it in the **Python** tab, so you can see what is being sent.
3. **Python calls the Arduino**: `Bridge.call("receive_message", message)` sends the string across the Bridge and runs the `receive_message` function registered on the MCU.
4. **The Arduino receives it**: `receive_message(String msg)` runs with the string as its argument.
5. **The Arduino prints it**: `Monitor.println(msg)` shows it in the **Serial Monitor** tab.
6. **The Arduino does nothing else**: `loop()` is empty. The MCU only acts when Python calls it.

`Bridge.provide_safe` registers the function so it runs inside the sketch's main loop, which is what makes it safe to print with `Monitor` from it (see Arduino's [Bridge and RPC library](https://docs.arduino.cc/tutorials/ventuno-q/bridge/) guide).

> [!NOTE]
> **Event-based instead of a continuous loop.** In a typical Arduino sketch, logic lives in `loop()` and runs forever. Here `loop()` is empty: the Arduino only reacts when Python sends a command over the Bridge. Python is the "brain", the Arduino is the "muscle". The workshop sketch below works the same way, except the commands come from ROS 2 instead of a Python loop.

This demo follows the Edge AI Camp exercise [Bridge 02: MPU MCU Bridge Message](https://docs.edgeaicamp.in/docs/exercises/mpu-mcu-bridge-message).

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

## Look at the workshop sketch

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
