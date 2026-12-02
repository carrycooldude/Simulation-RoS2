#!/usr/bin/env bash
# One-command ROS 2 Jazzy setup for the Arduino VENTUNO Q.
#
# Automates the steps of the official Arduino tutorial
# "Getting Started with ROS 2 on VENTUNO Q":
#   https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/
#
#   1. Check the board (arm64, Ubuntu 24.04).
#   2. Check internet access and update the system (and repair the known
#      qcom-adreno-common1 upgrade error).
#   3. Align and hold the ALSA packages to the Ubuntu 24.04 version ROS 2 needs.
#   4. Configure a UTF-8 locale.
#   5. Add the ROS 2 apt repository and signing key.
#   6. Install ros-jazzy-desktop, turtlesim, colcon, and rosdep.
#   7. Source ROS 2 automatically in every new terminal (~/.bashrc).
#   8. Download the workshop files (this repository) to ~/Simulation-RoS2,
#      or update them if they are already there.
#   9. Add a browser display, so GUI apps such as turtlesim can be seen without
#      a monitor at http://<board-ip>:6080 (export DISPLAY=:99).
#  10. Verify the install with the talker/listener demo.
#  11. Set up the workshop workspace (Gazebo Harmonic, bridges, Edge Impulse,
#      ~/ros2_ws build, model, simulation launcher) by running
#      Ubuntu/setup_workshop.sh, unless ~/ros2_ws is already preloaded.
#
# ROS 2 runs natively on the board's Ubuntu: no Docker container is needed.
# Works headless over SSH or the USB-C (ADB) shell. Safe to run again.
#
# Usage (on the VENTUNO Q, as the normal user, not root):
#   bash install_ros2_jazzy.sh
#   curl -fsSL https://raw.githubusercontent.com/carrycooldude/Simulation-RoS2/main/Ubuntu/install_ros2_jazzy.sh | bash
# Options (environment variables):
#   SKIP_UPGRADE=1   skip the full "apt upgrade" (faster on an already up-to-date board)
#   WEB_DISPLAY=0    do not set up the browser display
#   WEB_PORT=6080    port for the browser display
#   WORKSHOP=0       install ROS 2 only; skip the workshop workspace (stage 11)

set -euo pipefail

ROS_DISTRO_NAME=jazzy
ALSA_DEFAULT_VERSION=1.2.11-1ubuntu0.3
ALSA_PACKAGES=(libasound2t64 libasound2-data libasound2-dev)
LOG_FILE="$HOME/ros2_install.log"
WEB_DISPLAY="${WEB_DISPLAY:-1}"
WORKSHOP="${WORKSHOP:-1}"
WORKSPACE_STATUS="not set up"
WEB_PORT="${WEB_PORT:-6080}"
WEB_DISPLAY_NUM=99
WEB_DIR=/opt/ros2-web-display
REPO_URL=https://github.com/carrycooldude/Simulation-RoS2.git
REPO_DIR="${REPO_DIR:-$HOME/Simulation-RoS2}"
TOTAL_STEPS=11

APT=(sudo env DEBIAN_FRONTEND=noninteractive apt-get -y
     -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

step=0
say()  { step=$((step + 1)); printf '\n\033[1;34m[%d/%d] %s\033[0m\n' "$step" "$TOTAL_STEPS" "$*"; }
info() { printf '      %s\n' "$*"; }
ok()   { printf '      \033[1;32mOK\033[0m %s\n' "$*"; }
warn() { printf '      \033[1;33m!!\033[0m %s\n' "$*"; }
fail() { printf '\n\033[1;31mERROR:\033[0m %s\n' "$*" >&2; printf 'Full log: %s\n' "$LOG_FILE" >&2; exit 1; }
on_error() { local rc=$?; fail "Stopped unexpectedly at line $1 (exit code $rc). Run the same command again; if it repeats, share the log."; }
board_ip() { hostname -I 2>/dev/null | awk '{print $1}'; }

check_board() {
  say "Checking the board"
  [[ $EUID -ne 0 ]] || fail "Run this script as the normal user (for example arduino), not with sudo."
  [[ "$(uname -m)" == "aarch64" ]] || fail "Expected an arm64 (aarch64) VENTUNO Q, found $(uname -m)."
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ "${UBUNTU_CODENAME:-}" == "noble" ]] || fail "ROS 2 Jazzy needs Ubuntu 24.04 (noble); found ${PRETTY_NAME:-unknown}."
  ok "$(hostname), ${PRETTY_NAME}, $(uname -m)"
  info "You may be asked for your board password once (for sudo)."
  sudo -v || fail "sudo is required."
  # Keep sudo alive for the whole run.
  while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
  SUDO_KEEPALIVE=$!
  trap 'kill "$SUDO_KEEPALIVE" 2>/dev/null || true' EXIT
}

update_system() {
  say "Updating the system"
  if ! getent hosts packages.ros.org >/dev/null 2>&1; then
    fail "No internet/DNS on the board. Connect Wi-Fi first (sudo nmtui) and run the script again."
  fi
  ok "Internet reachable"
  "${APT[@]}" update
  if [[ "${SKIP_UPGRADE:-0}" == "1" ]]; then
    info "SKIP_UPGRADE=1: skipping apt upgrade"
  elif ! "${APT[@]}" --with-new-pkgs upgrade; then
    # Known VENTUNO Q issue: qcom-adreno-common1 overwrites a file from qcom-adreno-cl1.
    info "apt upgrade reported an error; applying the documented fix (apt --fix-broken install)"
    "${APT[@]}" --fix-broken install || fail "apt --fix-broken install failed."
    "${APT[@]}" --with-new-pkgs upgrade || fail "apt upgrade still fails after --fix-broken install."
  fi
  sudo apt-get check || fail "Package system is inconsistent; see the Troubleshooting section of the Arduino tutorial."
  ok "System up to date"
}

align_alsa() {
  say "Aligning ALSA audio packages with Ubuntu 24.04"
  local alsa_version="$ALSA_DEFAULT_VERSION" needs_alsa=0 pkg installed madison
  # Read the version list once; parsing it from a variable avoids pipes that
  # end early (SIGPIPE), which pipefail would turn into a silent exit.
  madison="$(apt-cache madison libasound2t64)"
  if ! awk -F'|' -v want="$alsa_version" '{gsub(/ /,"",$2)} $2 == want {found=1} END {exit !found}' <<<"$madison"; then
    # Ubuntu published a newer update: use the noble-updates version from ports.ubuntu.com.
    alsa_version="$(awk -F'|' '/ports\.ubuntu\.com/ && /noble-updates/ && !done {gsub(/ /,"",$2); print $2; done=1}' <<<"$madison")"
    [[ -n "$alsa_version" ]] || fail "Could not find the Ubuntu noble-updates version of libasound2t64."
  fi
  info "Target ALSA version: $alsa_version"
  for pkg in "${ALSA_PACKAGES[@]}"; do
    installed="$(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null || true)"
    [[ "$installed" == "$alsa_version" ]] || needs_alsa=1
  done
  if [[ $needs_alsa -eq 1 ]]; then
    sudo apt-mark unhold "${ALSA_PACKAGES[@]}" >/dev/null 2>&1 || true
    "${APT[@]}" --allow-downgrades --allow-change-held-packages install \
      "libasound2t64=$alsa_version" "libasound2-data=$alsa_version" "libasound2-dev=$alsa_version"
  fi
  sudo apt-mark hold "${ALSA_PACKAGES[@]}" >/dev/null
  ok "ALSA at $alsa_version and held ($(apt-mark showhold | grep -c -E '^(libasound2t64|libasound2-data|libasound2-dev)$') of 3 packages)"
}

configure_locale() {
  say "Configuring a UTF-8 locale"
  if locale 2>/dev/null | grep -qi 'utf-\?8'; then
    ok "Locale already UTF-8"
  else
    "${APT[@]}" install locales
    sudo locale-gen en_US en_US.UTF-8
    sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
    ok "Locale set to en_US.UTF-8"
  fi
  export LANG=en_US.UTF-8
}

add_ros_repository() {
  say "Adding the ROS 2 apt repository"
  "${APT[@]}" install software-properties-common curl git
  sudo add-apt-repository -y universe
  # A board prepared with the newer ros2-apt-source package already has the repository
  # in another file; adding a second entry with a different key makes apt fail.
  if grep -rlsq 'packages.ros.org/ros2' /etc/apt/sources.list.d/ --exclude=ros2.list; then
    ok "ROS 2 repository already configured ($(grep -rls 'packages.ros.org/ros2' /etc/apt/sources.list.d/ --exclude=ros2.list | head -1))"
  else
    # shellcheck disable=SC1091
    . /etc/os-release
    sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
      -o /usr/share/keyrings/ros-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu ${UBUNTU_CODENAME} main" \
      | sudo tee /etc/apt/sources.list.d/ros2.list >/dev/null
    ok "ROS 2 repository configured"
  fi
  "${APT[@]}" update
}

install_ros() {
  say "Installing ROS 2 ${ROS_DISTRO_NAME} desktop, turtlesim, colcon and rosdep (this is the long step)"
  "${APT[@]}" install \
    "ros-${ROS_DISTRO_NAME}-desktop" \
    "ros-${ROS_DISTRO_NAME}-turtlesim" \
    python3-colcon-common-extensions \
    python3-rosdep
  if [[ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]]; then
    sudo rosdep init
  fi
  rosdep update || warn "rosdep update failed (network?); it is only needed for building workspaces."
  ok "ROS 2 ${ROS_DISTRO_NAME} installed"
}

persist_environment() {
  say "Sourcing ROS 2 in every new terminal"
  local source_line="source /opt/ros/${ROS_DISTRO_NAME}/setup.bash"
  if grep -qxF "$source_line" "$HOME/.bashrc" 2>/dev/null; then
    ok ".bashrc already sources ROS 2"
  else
    echo "$source_line" >> "$HOME/.bashrc"
    ok "Added '$source_line' to ~/.bashrc"
  fi
}

get_workshop_files() {
  say "Getting the workshop files"
  if [[ -d "$REPO_DIR/.git" ]]; then
    if git -C "$REPO_DIR" pull --ff-only; then
      ok "Workshop files updated in $REPO_DIR"
    else
      warn "Could not update $REPO_DIR (local changes or no network); keeping the existing copy."
    fi
  elif [[ -e "$REPO_DIR" ]]; then
    warn "$REPO_DIR exists but is not a git checkout; leaving it unchanged."
  elif git clone --depth 1 "$REPO_URL" "$REPO_DIR"; then
    ok "Workshop files downloaded to $REPO_DIR"
  else
    warn "Could not download the workshop files. Later, run: git clone $REPO_URL $REPO_DIR"
  fi
}

setup_web_display() {
  say "Adding the browser display (see GUI apps without a monitor)"
  if [[ "$WEB_DISPLAY" == "0" ]]; then
    info "WEB_DISPLAY=0: skipping"
    return
  fi
  # Virtual X display :99 (TigerVNC), shown in a web browser by noVNC/websockify.
  "${APT[@]}" install tigervnc-standalone-server novnc websockify

  # Our own web root: links to the noVNC files plus an index page that opens the viewer.
  sudo install -d "$WEB_DIR/www"
  sudo cp -rs --remove-destination /usr/share/novnc/. "$WEB_DIR/www/"
  sudo rm -f "$WEB_DIR/www/index.html"
  printf '<!doctype html><meta http-equiv="refresh" content="0; url=vnc.html?autoconnect=true&amp;resize=scale">\n' \
    | sudo tee "$WEB_DIR/www/index.html" >/dev/null

  sudo tee "$WEB_DIR/start.sh" >/dev/null <<EOF
#!/bin/sh
# Virtual X display :${WEB_DISPLAY_NUM}, viewable at http://<board-ip>:${WEB_PORT}
set -e
VNC_PORT=$((5900 + WEB_DISPLAY_NUM))
rm -f /tmp/.X${WEB_DISPLAY_NUM}-lock /tmp/.X11-unix/X${WEB_DISPLAY_NUM}
Xtigervnc :${WEB_DISPLAY_NUM} -geometry 1024x768 -depth 24 \\
  -SecurityTypes None -localhost -rfbport "\$VNC_PORT" -AlwaysShared -ac -nolisten tcp &
exec websockify --web ${WEB_DIR}/www ${WEB_PORT} "127.0.0.1:\$VNC_PORT"
EOF
  sudo chmod 755 "$WEB_DIR/start.sh"

  sudo tee /etc/systemd/system/ros2-web-display.service >/dev/null <<EOF
[Unit]
Description=Browser display for ROS 2 GUI apps (DISPLAY=:${WEB_DISPLAY_NUM}, http port ${WEB_PORT})
After=network-online.target

[Service]
User=${USER}
ExecStart=${WEB_DIR}/start.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
  sudo systemctl daemon-reload
  sudo systemctl enable ros2-web-display.service >/dev/null 2>&1
  sudo systemctl restart ros2-web-display.service

  local _
  for _ in $(seq 1 15); do
    if curl -fs -o /dev/null "http://127.0.0.1:${WEB_PORT}/vnc.html"; then
      ok "Browser display running: http://$(board_ip):${WEB_PORT} (use DISPLAY=:${WEB_DISPLAY_NUM})"
      return
    fi
    sleep 1
  done
  warn "Browser display did not answer on port ${WEB_PORT}. Check: systemctl status ros2-web-display"
}

verify_install() {
  say "Verifying with the talker/listener demo"
  set +u
  # shellcheck disable=SC1090
  source "/opt/ros/${ROS_DISTRO_NAME}/setup.bash"
  set -u
  # Keep discovery on this board so the test cannot hear other boards on the network.
  export ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST
  # Own process group, so the whole talker process tree can be stopped afterwards.
  setsid ros2 run demo_nodes_cpp talker >/dev/null 2>&1 &
  local talker=$! heard
  heard="$(timeout 15 ros2 run demo_nodes_cpp listener 2>&1 | grep -m1 'I heard' || true)"
  kill -INT -- "-$talker" 2>/dev/null || true
  wait "$talker" 2>/dev/null || true
  [[ -n "$heard" ]] || fail "The listener did not receive talker messages within 15 seconds."
  ok "Listener received: ${heard#*: }"
}

setup_workspace() {
  say "Setting up the workshop workspace (Gazebo, Edge Impulse, ~/ros2_ws)"
  if [[ "$WORKSHOP" == "0" ]]; then
    info "WORKSHOP=0: skipping"
    WORKSPACE_STATUS="skipped (WORKSHOP=0)"
    return
  fi
  if [[ -f "$HOME/ros2_ws/install/setup.bash" ]]; then
    ok "Workshop workspace already present in ~/ros2_ws (preloaded); skipping"
    WORKSPACE_STATUS="ready (preloaded) in ~/ros2_ws"
    return
  fi
  [[ -f "$REPO_DIR/Ubuntu/setup_workshop.sh" ]] \
    || fail "Workshop files are missing, so the workspace cannot be set up. Check the network and run this installer again."
  info "Running $REPO_DIR/Ubuntu/setup_workshop.sh (its own steps are numbered 1-8; this is the second long step)"
  export REPO_DIR
  if ! bash "$REPO_DIR/Ubuntu/setup_workshop.sh"; then
    fail "ROS 2 is installed and working, but the workshop workspace setup failed (see above and ~/workshop_setup.log). Run this installer again to retry."
  fi
  ok "Workshop workspace ready in ~/ros2_ws"
  WORKSPACE_STATUS="ready in ~/ros2_ws (log out and back in once before Step 5)"
}

finish() {
  local web_line=" Browser display: not installed (WEB_DISPLAY=0)"
  if [[ "$WEB_DISPLAY" != "0" ]]; then
    web_line=" Browser display: http://$(board_ip):${WEB_PORT}  (GUI apps: export DISPLAY=:${WEB_DISPLAY_NUM})"
  fi
  cat <<EOF

============================================================
 ROS 2 ${ROS_DISTRO_NAME^} is installed and working on $(hostname).
${web_line}
 Open a NEW terminal (or run: source ~/.bashrc) to use ros2.
 Workshop files: $REPO_DIR
 Workshop workspace: ${WORKSPACE_STATUS}
 Next: workbook Step 2 - run turtlesim.
 Log saved to $LOG_FILE
============================================================
EOF
}

main() {
  # Keep a full log for the facilitator while still showing progress on screen.
  exec > >(tee -a "$LOG_FILE") 2>&1
  # Never stop silently: report the failing line if any command fails unexpectedly.
  set -E
  trap 'on_error $LINENO' ERR
  echo "=== ROS 2 ${ROS_DISTRO_NAME} install started $(date) ==="
  check_board
  update_system
  align_alsa
  configure_locale
  add_ros_repository
  install_ros
  persist_environment
  get_workshop_files
  setup_web_display
  verify_install
  setup_workspace
  finish
}

# Everything runs from main, so a partially downloaded script (curl | bash) never runs half-way.
main "$@"
