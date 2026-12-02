#!/usr/bin/env bash
# Set up the workshop's ROS 2 workspace on an Arduino VENTUNO Q from this GitHub repository.
#
# install_ros2_jazzy.sh runs this as its last stage when ~/ros2_ws is not preloaded.
# It can also be run on its own, after ROS 2 is installed:
#   1. Check that ROS 2 Jazzy is installed.
#   2. Add the Gazebo package source (packages.osrfoundation.org).
#   3. Install Gazebo Harmonic, the ROS-Gazebo bridges, and the workshop's packages.
#   4. Make the Gazebo camera renderer's shaders available (needed by the simulated camera).
#   5. Install the Edge Impulse and Arduino Router Python SDKs.
#   6. Copy the workspace from the repository to ~/ros2_ws and build it.
#   7. Install the Edge Impulse model and ~/run_ventunoq_sim.sh.
#   8. Give this user access to the board's Arduino Router (for the microcontroller step).
#
# Usage (on the VENTUNO Q, as the normal user, not root):
#   git clone https://github.com/carrycooldude/Simulation-RoS2.git ~/Simulation-RoS2
#   bash ~/Simulation-RoS2/Ubuntu/setup_workshop.sh
# Safe to run again.

set -euo pipefail

REPO_URL=https://github.com/carrycooldude/Simulation-RoS2.git
REPO_DIR="${REPO_DIR:-$HOME/Simulation-RoS2}"
WS="$HOME/ros2_ws"
MODEL_SRC="models/demo-ros2-ventunoq-simulation-linux-aarch64-v3-impulse.eim"
MODEL_DST="$WS/models/edgeimpulse/ventunoq_obstacle_cpu.eim"
LOG_FILE="$HOME/workshop_setup.log"
TOTAL_STEPS=8

APT=(sudo env DEBIAN_FRONTEND=noninteractive apt-get -y
     -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

step=0
say()  { step=$((step + 1)); printf '\n\033[1;34m[%d/%d] %s\033[0m\n' "$step" "$TOTAL_STEPS" "$*"; }
info() { printf '      %s\n' "$*"; }
ok()   { printf '      \033[1;32mOK\033[0m %s\n' "$*"; }
warn() { printf '      \033[1;33m!!\033[0m %s\n' "$*"; }
fail() { printf '\n\033[1;31mERROR:\033[0m %s\n' "$*" >&2; printf 'Full log: %s\n' "$LOG_FILE" >&2; exit 1; }
on_error() { local rc=$?; fail "Stopped unexpectedly at line $1 (exit code $rc). Run the same command again; if it repeats, share the log."; }

check_ros() {
  say "Checking ROS 2"
  [[ $EUID -ne 0 ]] || fail "Run this script as the normal user (for example arduino), not with sudo."
  [[ -f /opt/ros/jazzy/setup.bash ]] || fail "ROS 2 Jazzy is not installed. Run install_ros2_jazzy.sh first (workbook Step 1)."
  ok "ROS 2 Jazzy found"
  sudo -v || fail "sudo is required."
  while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
  SUDO_KEEPALIVE=$!
  trap 'kill "$SUDO_KEEPALIVE" 2>/dev/null || true' EXIT
}

add_gazebo_source() {
  say "Adding the Gazebo package source"
  getent hosts packages.osrfoundation.org >/dev/null 2>&1 \
    || fail "No internet/DNS on the board. Connect Wi-Fi first (sudo nmtui) and run the script again."
  if [[ -f /etc/apt/sources.list.d/gazebo-stable.list ]]; then
    ok "Gazebo source already configured"
  else
    # shellcheck disable=SC1091
    . /etc/os-release
    sudo install -d -m 0755 /usr/share/keyrings
    sudo curl -fsSL https://packages.osrfoundation.org/gazebo.gpg -o /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable ${UBUNTU_CODENAME} main" \
      | sudo tee /etc/apt/sources.list.d/gazebo-stable.list >/dev/null
    ok "Gazebo source added"
  fi
  "${APT[@]}" update
}

install_packages() {
  say "Installing Gazebo Harmonic and the workshop packages (the long step)"
  "${APT[@]}" install \
    ros-jazzy-ros-gz-bridge ros-jazzy-ros-gz-image ros-jazzy-vision-msgs \
    ros-jazzy-diagnostic-msgs ros-jazzy-diagnostic-updater ros-dev-tools \
    python3-colcon-common-extensions python3-opencv python3-numpy python3-requests \
    python3-msgpack python3-watchdog python3-pyaudio python3-pip git \
    gz-sim8-cli gz-tools2 libgz-sim8-plugins \
    libgz-physics7-dartsim libgz-physics7-bullet libgz-rendering8-ogre2
  ok "Packages installed"
}

setup_render_media() {
  say "Preparing the Gazebo camera renderer"
  local media="$HOME/ros-rendering-vendor/opt/ros/jazzy/opt/gz_rendering_vendor/share/gz/gz-rendering8/ogre2/media"
  if [[ -d "$media/Hlms/Unlit/GLSL" ]]; then
    ok "Renderer shaders already present"
    return
  fi
  mkdir -p "$HOME/.cache/ros-rendering-vendor"
  (cd "$HOME/.cache/ros-rendering-vendor" && apt-get download ros-jazzy-gz-rendering-vendor)
  dpkg-deb -x "$HOME/.cache/ros-rendering-vendor"/ros-jazzy-gz-rendering-vendor_*.deb "$HOME/ros-rendering-vendor"
  [[ -d "$media/Hlms/Unlit/GLSL" ]] || warn "Renderer shaders not found after extraction; the simulated camera may not work."
  ok "Renderer shaders extracted to ~/ros-rendering-vendor"
}

install_python_sdks() {
  say "Installing the Edge Impulse and Arduino Router Python SDKs"
  python3 -m pip install --user --break-system-packages edge_impulse_linux arduino-router-bridge
  ok "Python SDKs installed"
}

build_workspace() {
  say "Copying the workspace from GitHub and building it"
  if [[ -d "$REPO_DIR/.git" ]]; then
    git -C "$REPO_DIR" pull --ff-only || warn "Could not update $REPO_DIR; using the existing copy."
  else
    git clone --depth 1 "$REPO_URL" "$REPO_DIR"
  fi
  mkdir -p "$WS/src"
  cp -a "$REPO_DIR/Ubuntu/ros2_ws/src/." "$WS/src/"
  set +u
  # shellcheck disable=SC1091
  source /opt/ros/jazzy/setup.bash
  set -u
  [[ -f /etc/ros/rosdep/sources.list.d/20-default.list ]] || sudo rosdep init
  rosdep update || warn "rosdep update failed; continuing with the installed packages."
  (cd "$WS" && rosdep install --from-paths src --ignore-src -r -y --skip-keys "ament_python python3-arduino-router-bridge") \
    || warn "rosdep could not install every dependency; the build below shows whether anything is missing."
  (cd "$WS" && colcon build --symlink-install) || fail "Workspace build failed. See the colcon output above."
  ok "Workspace built in $WS"
}

install_model_and_launcher() {
  say "Installing the Edge Impulse model and the simulation launcher"
  mkdir -p "$(dirname "$MODEL_DST")"
  if [[ -f "$MODEL_DST" ]]; then
    ok "Model already present: $MODEL_DST"
  else
    install -m 755 "$REPO_DIR/$MODEL_SRC" "$MODEL_DST"
    ok "Model installed: $MODEL_DST"
  fi
  install -m 755 "$REPO_DIR/Ubuntu/run_ventunoq_sim.sh" "$HOME/run_ventunoq_sim.sh"
  ok "Launcher installed: ~/run_ventunoq_sim.sh"
}

setup_router_access() {
  say "Giving this user access to the Arduino Router"
  if ! getent group arduino-router >/dev/null; then
    warn "No arduino-router group on this board; the microcontroller step (Step 11) needs the Arduino Router service."
    return
  fi
  if id -nG "$USER" | tr ' ' '\n' | grep -qx arduino-router; then
    ok "$USER is in the arduino-router group"
  else
    sudo usermod -aG arduino-router "$USER"
    warn "Added $USER to arduino-router. Log out of SSH and back in before Step 5."
  fi
  if docker image inspect ventunoq/arduino-router-ros-proxy:jazzy >/dev/null 2>&1; then
    ok "RouterBridge proxy image present (the launcher runs it in Docker)"
  else
    ok "No proxy image; the launcher runs the RouterBridge proxy natively from the workspace"
  fi
}

main() {
  exec > >(tee -a "$LOG_FILE") 2>&1
  # Never stop silently: report the failing line if any command fails unexpectedly.
  set -E
  trap 'on_error $LINENO' ERR
  echo "=== Workshop workspace setup started $(date) ==="
  check_ros
  add_gazebo_source
  install_packages
  setup_render_media
  install_python_sdks
  build_workspace
  install_model_and_launcher
  setup_router_access
  cat <<EOF

============================================================
 Workshop workspace is ready in $WS.
 Next: workbook Step 4 (open a new terminal first).
 Log saved to $LOG_FILE
============================================================
EOF
}

main "$@"
