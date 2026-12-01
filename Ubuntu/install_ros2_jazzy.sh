#!/usr/bin/env bash
# One-command ROS 2 Jazzy setup for the Arduino VENTUNO Q.
#
# Automates the steps of the official Arduino tutorial
# "Getting Started with ROS 2 on VENTUNO Q":
#   https://docs.arduino.cc/tutorials/ventuno-q/getting-started-ros2/
#
#   1. Update the system (and repair the known qcom-adreno-common1 upgrade error).
#   2. Align and hold the ALSA packages to the Ubuntu 24.04 version ROS 2 needs.
#   3. Configure a UTF-8 locale.
#   4. Add the ROS 2 apt repository and signing key.
#   5. Install ros-jazzy-desktop, turtlesim, colcon, and rosdep.
#   6. Source ROS 2 automatically in every new terminal (~/.bashrc).
#   7. Verify the install with the talker/listener demo.
#
# Works headless over SSH or the USB-C (ADB) shell: no display is needed.
# Safe to run again; finished steps are skipped.
#
# Usage (on the VENTUNO Q, as the normal user, not root):
#   bash install_ros2_jazzy.sh
# Options (environment variables):
#   SKIP_UPGRADE=1   skip the full "apt upgrade" (faster on an already up-to-date board)

set -euo pipefail

ROS_DISTRO_NAME=jazzy
ALSA_DEFAULT_VERSION=1.2.11-1ubuntu0.3
ALSA_PACKAGES=(libasound2t64 libasound2-data libasound2-dev)
LOG_FILE="$HOME/ros2_install.log"

APT=(sudo env DEBIAN_FRONTEND=noninteractive apt-get -y
     -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

step=0
say()  { step=$((step + 1)); printf '\n\033[1;34m[%d/8] %s\033[0m\n' "$step" "$*"; }
info() { printf '      %s\n' "$*"; }
ok()   { printf '      \033[1;32mOK\033[0m %s\n' "$*"; }
fail() { printf '\n\033[1;31mERROR:\033[0m %s\n' "$*" >&2; printf 'Full log: %s\n' "$LOG_FILE" >&2; exit 1; }

# Keep a full log for the facilitator while still showing progress on screen.
exec > >(tee -a "$LOG_FILE") 2>&1
echo "=== ROS 2 ${ROS_DISTRO_NAME} install started $(date) ==="

# ---------------------------------------------------------------------------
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
if ! getent hosts packages.ros.org >/dev/null 2>&1; then
  fail "No internet/DNS on the board. Connect Wi-Fi first (sudo nmtui) and run the script again."
fi
ok "Internet reachable"

# ---------------------------------------------------------------------------
say "Updating the system"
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

# ---------------------------------------------------------------------------
say "Aligning ALSA audio packages with Ubuntu 24.04"
alsa_version="$ALSA_DEFAULT_VERSION"
if ! apt-cache madison libasound2t64 | awk -F'|' '{gsub(/ /,"",$2); print $2}' | grep -qx "$alsa_version"; then
  # Ubuntu published a newer update: use the noble-updates version from ports.ubuntu.com.
  alsa_version="$(apt-cache madison libasound2t64 | awk -F'|' '/ports\.ubuntu\.com/ && /noble-updates/ {gsub(/ /,"",$2); print $2; exit}')"
  [[ -n "$alsa_version" ]] || fail "Could not find the Ubuntu noble-updates version of libasound2t64."
fi
info "Target ALSA version: $alsa_version"
needs_alsa=0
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

# ---------------------------------------------------------------------------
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

# ---------------------------------------------------------------------------
say "Adding the ROS 2 apt repository"
"${APT[@]}" install software-properties-common curl
sudo add-apt-repository -y universe
# A board prepared with the newer ros2-apt-source package already has the repository
# in another file; adding a second entry with a different key makes apt fail.
if grep -rlsq 'packages.ros.org/ros2' /etc/apt/sources.list.d/ --exclude=ros2.list; then
  ok "ROS 2 repository already configured ($(grep -rls 'packages.ros.org/ros2' /etc/apt/sources.list.d/ --exclude=ros2.list | head -1))"
else
  sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    -o /usr/share/keyrings/ros-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu ${UBUNTU_CODENAME} main" \
    | sudo tee /etc/apt/sources.list.d/ros2.list >/dev/null
  ok "ROS 2 repository configured"
fi
"${APT[@]}" update

# ---------------------------------------------------------------------------
say "Installing ROS 2 ${ROS_DISTRO_NAME} desktop, turtlesim, colcon and rosdep (this is the long step)"
"${APT[@]}" install \
  "ros-${ROS_DISTRO_NAME}-desktop" \
  "ros-${ROS_DISTRO_NAME}-turtlesim" \
  python3-colcon-common-extensions \
  python3-rosdep
if [[ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]]; then
  sudo rosdep init
fi
rosdep update || info "rosdep update failed (network?); it is only needed for building workspaces."
ok "ROS 2 ${ROS_DISTRO_NAME} installed"

# ---------------------------------------------------------------------------
say "Sourcing ROS 2 in every new terminal"
SOURCE_LINE="source /opt/ros/${ROS_DISTRO_NAME}/setup.bash"
if grep -qxF "$SOURCE_LINE" "$HOME/.bashrc" 2>/dev/null; then
  ok ".bashrc already sources ROS 2"
else
  echo "$SOURCE_LINE" >> "$HOME/.bashrc"
  ok "Added '$SOURCE_LINE' to ~/.bashrc"
fi

# ---------------------------------------------------------------------------
say "Verifying with the talker/listener demo"
set +u
# shellcheck disable=SC1090
source "/opt/ros/${ROS_DISTRO_NAME}/setup.bash"
set -u
# Keep discovery on this board so the test cannot hear other boards on the network.
export ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST
ros2 run demo_nodes_cpp talker >/dev/null 2>&1 &
TALKER=$!
heard="$(timeout 15 ros2 run demo_nodes_cpp listener 2>&1 | grep -m1 'I heard' || true)"
kill -INT "$TALKER" 2>/dev/null || true
wait "$TALKER" 2>/dev/null || true
[[ -n "$heard" ]] || fail "The listener did not receive talker messages within 15 seconds."
ok "Listener received: ${heard#*: }"

cat <<EOF

============================================================
 ROS 2 ${ROS_DISTRO_NAME^} is installed and working on $(hostname).
 Open a NEW terminal (or run: source ~/.bashrc) to use ros2.
 Next: workbook Step 2 - run turtlesim over SSH.
 Log saved to $LOG_FILE
============================================================
EOF
