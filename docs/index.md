<p align="center">
  <a href="https://rosconindia.in/"><img src="assets/roscon-india-2026-logo.png" alt="ROSCon India 2026, Bengaluru" width="180"></a>
</p>

# Creating robots with the Arduino VENTUNO Q and ROS 2

Hands-on workshop at **[ROSCon India 2026](https://rosconindia.in/)**, presented by [Arduino](https://www.arduino.cc/) and [Qualcomm](https://www.qualcomm.com/).

| | |
|---|---|
| Date | Wednesday 2 December 2026, 14:00–17:30 |
| Venue | JN Tata Auditorium, IISc Bengaluru |
| Length | Three and a half hours: a presentation, then hands-on in small groups |
| Session overview | [Workshop flyer (PDF)](https://drive.google.com/file/d/1EdZmidR9OcRPYOWFnlLY1VjoRfJmmGNi/view) |

## The goal

Build a robot application on the Arduino VENTUNO Q, from first boot to a running system:

- **ROS 2** runs on the board's Linux side.
- A **Gazebo** simulation gives you a rover with a camera.
- An **Edge Impulse** model on the board decides whether the path is `clear` or has an `obstacle`.
- A **safety controller** only lets the rover drive when the path is clear.
- The board's **microcontroller** is controlled from ROS 2 through the new Arduino ROS bridge library.

## How the workshop is divided

| Part | What happens | Guide | Time |
|---|---|---|---|
| 1. Presentation | The VENTUNO Q, ROS 2, Edge AI with Edge Impulse, and the Arduino ROS bridge | | 14:00–14:30 |
| 2. Set up | Connect to the board, install ROS 2, try turtlesim | [Steps 0–2](guide/connect.md) | 14:30–15:15 |
| 3. Arduino App Lab | Look at the sketch that runs on the microcontroller | [Step 3](guide/app-lab.md) | 15:15–15:30 |
| 4. Simulation and Edge AI | Run the Gazebo rover, read the Edge Impulse result, drive it through the safety gate | [Steps 4–10](guide/simulation.md) | 15:30–16:40 |
| 5. ROS 2 to the microcontroller | GPIO control over ROS 2 | [Step 11](guide/routerbridge.md) | 16:40–17:05 |
| 6. Wrap-up | Review what ran where, questions | [Step 12](guide/wrap-up.md) | 17:05–17:30 |

Times are approximate.

## Your kit

| Item | Qty |
|---|---|
| Arduino VENTUNO Q | 1 |
| Power adapter for the VENTUNO Q | 1 |
| Camera | Optional |

A camera is optional: the Gazebo simulation provides the rover's camera images, so the whole workshop runs without one.

## Get started

1. Read [About the workshop](workshop.md) for who it is for and what to bring.
2. Check your laptop with [Before you begin](guide/before-you-begin.md).
3. Follow the guide from [Step 0: Connect](guide/connect.md).

Stuck? See [Troubleshooting](troubleshooting.md).

---

ROS is a trademark of Open Source Robotics Foundation. Arduino and VENTUNO are trademarks of Arduino S.r.l. This guide is community material and is not endorsed by either. The ROSCon India 2026 logo belongs to [ROSCon India](https://rosconindia.in/) and is used to identify the event.
