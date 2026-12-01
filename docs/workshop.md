<p align="center">
  <a href="https://rosconindia.in/"><img src="assets/roscon-india-2026-logo.png" alt="ROSCon India 2026, Bengaluru" width="180"></a>
</p>

# About the workshop

**Creating robots with the Arduino VENTUNO Q and ROS 2**, a hands-on workshop at [ROSCon India 2026](https://rosconindia.in/), presented by Arduino and Qualcomm Developer Relations.

## The event

ROSCon India 2026 is the fourth edition of the conference for the ROS community in India, held 2–4 December 2026 at JN Tata Auditorium, IISc Bengaluru. Day one (2 December) is a workshop day with parallel workshops; 3–4 December are conference days with keynotes, ROS talks, panels, a startup showcase, and an exhibit floor. See [rosconindia.in](https://rosconindia.in/) for the programme and tickets.

## Session details

| | |
|---|---|
| Date | Wednesday 2 December 2026, afternoon session 14:00–17:30 |
| Venue | JN Tata Auditorium, IISc Bengaluru |
| Length | Three and a half hours |
| Presented by | Arduino / Qualcomm Developer Relations |
| Format | Hands-on: boards are provided and shared in small groups; you work from your own laptop |
| Flyer | [Session overview (PDF)](https://drive.google.com/file/d/1EdZmidR9OcRPYOWFnlLY1VjoRfJmmGNi/view) |

## What the session covers

- Using the VENTUNO Q through **Arduino App Lab**, and as a single-board computer in its own right.
- Bringing the board up under **ROS 2**.
- Running **Edge AI** on it, with Arduino and Edge Impulse.
- Wiring the two together with the new **Arduino ROS bridge library** and the Edge Impulse ROS nodes: an alternative to micro-ROS for driving a microcontroller from ROS 2.

## Schedule

| Part | Guide | About |
|---|---|---|
| 1. Set up: connect, install ROS 2, turtlesim | [Steps 0–2](guide/connect.md) | 60 min |
| 2. Arduino App Lab: the microcontroller sketch | [Step 3](guide/app-lab.md) | 15 min |
| 3. Simulation and Edge AI: Gazebo rover, classifier, safety gate | [Steps 4–10](guide/simulation.md) | 75 min |
| 4. ROS 2 to the microcontroller with the Arduino ROS bridge | [Step 11](guide/routerbridge.md) | 30 min |
| 5. Wrap-up and questions | [Step 12](guide/wrap-up.md) | 30 min |

Times are approximate; the ROS 2 install time depends on the venue network.

## Who it is for

- Roboticists and developers with basic ROS 2 knowledge (nodes, topics, building a workspace). Every command is written out in this guide, so newer users can follow along too.
- No Edge AI or Arduino background is needed.

## What to bring

- A laptop set up as in the [laptop checklist](guide/before-you-begin.md#laptop-checklist), including **Arduino App Lab** installed before you arrive.
- You do not need to bring a board. Each group gets a kit:

| Item | Qty |
|---|---|
| Arduino VENTUNO Q | 1 |
| Power adapter for the VENTUNO Q | 1 |

## What you will learn

- What the Arduino VENTUNO Q is, and how to use it through Arduino App Lab and as a single-board computer.
- Installing ROS 2 Jazzy on the board and using the core tools: nodes, topics, services.
- Running a Gazebo simulation on the board and viewing it from your laptop.
- Using an Edge Impulse model inside ROS 2, and gating robot motion on its result.
- Driving a microcontroller from ROS 2 with the Arduino ROS bridge library, instead of micro-ROS.

## Who is running it

| | |
|---|---|
| **Shivay Lamba** | Lead Engineer, Developer Relations, Qualcomm Technologies, India |
| **Kartikey Rawat** | Senior Engineer, Developer Relations, Qualcomm Technologies, India |

## Software stack

| Layer | Version used |
|---|---|
| Board OS | Ubuntu 24.04 arm64 |
| ROS 2 | Jazzy Jalisco (LTS) |
| Simulator | Gazebo Harmonic (Gazebo Sim 8) |
| Edge AI | Edge Impulse Linux `.eim` model via `edgeimpulse_ros` |
| Microcontroller bridge | `arduino_router_ros`, `Arduino_RouterBridge_ROS` |
| IDE | Arduino App Lab |

## Notes

- The rover, camera, and obstacle are simulated. The safety controller is a teaching example, not a certified safety system.
- Inference runs on the VENTUNO Q, but this workshop does not measure NPU acceleration. See [What ran where](guide/wrap-up.md#what-ran-where-and-what-we-did-not-prove).
- All material, scripts, and the ROS 2 workspace are in the [GitHub repository](https://github.com/carrycooldude/Simulation-RoS2).

Next: [Before you begin](guide/before-you-begin.md)
