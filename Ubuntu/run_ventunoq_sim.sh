#!/usr/bin/env bash
set -euo pipefail
set +u
source /opt/ros/jazzy/setup.bash
source "$HOME/ros2_ws/install/setup.bash"
set -u
export GZ_CONFIG_PATH="/usr/share/gz${GZ_CONFIG_PATH:+:$GZ_CONFIG_PATH}"
PLUGIN_COMPAT="$HOME/.local/lib/gz-plugin-compat"
mkdir -p "$PLUGIN_COMPAT"
ln -sfn /usr/lib/aarch64-linux-gnu/gz-physics-7/engine-plugins/libgz-physics7-dartsim-plugin.so.7 "$PLUGIN_COMPAT/libgz-physics-dartsim-plugin.so"
ln -sfn /usr/lib/aarch64-linux-gnu/gz-rendering-8/engine-plugins/libgz-rendering8-ogre2.so.8 "$PLUGIN_COMPAT/libgz-rendering-ogre2.so"
export GZ_SIM_PHYSICS_ENGINE_PATH="$PLUGIN_COMPAT:/usr/lib/aarch64-linux-gnu/gz-physics-7/engine-plugins${GZ_SIM_PHYSICS_ENGINE_PATH:+:$GZ_SIM_PHYSICS_ENGINE_PATH}"
export GZ_SIM_RENDER_ENGINE_PATH="$PLUGIN_COMPAT:/usr/lib/aarch64-linux-gnu/gz-rendering-8/engine-plugins${GZ_SIM_RENDER_ENGINE_PATH:+:$GZ_SIM_RENDER_ENGINE_PATH}"
OGRE_MEDIA="$HOME/ros-rendering-vendor/opt/ros/jazzy/opt/gz_rendering_vendor/share/gz/gz-rendering8/ogre2/media"
if [[ -d "$OGRE_MEDIA/Hlms/Unlit/GLSL" ]]; then
  export OGRE2_RESOURCE_PATH="/usr/lib/OGRE-Next${OGRE2_RESOURCE_PATH:+:$OGRE2_RESOURCE_PATH}"
  export GZ_RENDERING_RESOURCE_PATH="${OGRE_MEDIA%/ogre2/media}${GZ_RENDERING_RESOURCE_PATH:+:$GZ_RENDERING_RESOURCE_PATH}"
fi
# Each workshop group on a shared LAN needs its own ROS_DOMAIN_ID and GZ_PARTITION.
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-0}"
export GZ_PARTITION="${GZ_PARTITION:-ventunoq_demo_ros2}"
echo "Using ROS_DOMAIN_ID=$ROS_DOMAIN_ID GZ_PARTITION=$GZ_PARTITION"
# Print the value after "src" in `ip route` output (its field position varies).
route_src() { awk '{for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit }}'; }
# Advertise from the board LAN address and relay Gazebo discovery to the SSH client.
if [[ -n "${SSH_CLIENT:-}" ]]; then
  GZ_REMOTE_HOST="${SSH_CLIENT%% *}"
  if [[ "$GZ_REMOTE_HOST" == 127.* || "$GZ_REMOTE_HOST" == "::1" ]]; then
    # SSH over USB (adb forward) arrives from localhost: the laptop's LAN IP is unknown.
    [[ -n "${GZ_RELAY:-}" ]] || echo "WARNING: connected through localhost (USB?). Set GZ_RELAY=<LAPTOP_IP> for the Gazebo display." >&2
  elif [[ "$GZ_REMOTE_HOST" != *:* ]]; then
    export GZ_IP="${GZ_IP:-$(ip -4 route get "$GZ_REMOTE_HOST" 2>/dev/null | route_src)}"
    export GZ_RELAY="${GZ_RELAY:-$GZ_REMOTE_HOST}"
  fi
fi
if [[ -z "${GZ_IP:-}" ]]; then
  # Source address the board uses for its default route (no packet is sent).
  DEFAULT_SRC="$(ip -4 route get 1.1.1.1 2>/dev/null | route_src || true)"
  [[ -z "$DEFAULT_SRC" ]] || export GZ_IP="$DEFAULT_SRC"
fi
echo "Using GZ_IP=${GZ_IP:-unset} GZ_RELAY=${GZ_RELAY:-unset}"
PROXY_NAME=ventunoq-arduino-ros-proxy
PROXY_IMAGE=ventunoq/arduino-router-ros-proxy:jazzy
ROUTER_GID="$(getent group arduino-router | cut -d: -f3 || true)"
DOCKERFILE="$HOME/ros2_ws/docker/arduino-router-proxy.Dockerfile"
if ! docker image inspect "$PROXY_IMAGE" >/dev/null 2>&1 && [[ -f "$DOCKERFILE" ]]; then
  docker build --network=host -f "$DOCKERFILE" -t "$PROXY_IMAGE" "$HOME/ros2_ws/docker"
fi
if docker image inspect "$PROXY_IMAGE" >/dev/null 2>&1; then
  # Prepared boards: run the RouterBridge proxy in its Docker container.
  # Recreate the proxy if it was created for a different ROS domain.
  if docker container ls -a --format '{{.Names}}' | grep -qx "$PROXY_NAME"; then
    PROXY_DOMAIN="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$PROXY_NAME" | sed -n 's/^ROS_DOMAIN_ID=//p')"
    if [[ "$PROXY_DOMAIN" != "$ROS_DOMAIN_ID" ]]; then
      echo "Recreating $PROXY_NAME for ROS_DOMAIN_ID=$ROS_DOMAIN_ID (was ${PROXY_DOMAIN:-unset})"
      docker rm -f "$PROXY_NAME" >/dev/null
    fi
  fi
  if ! docker ps --format '{{.Names}}' | grep -qx "$PROXY_NAME"; then
    if docker container ls -a --format '{{.Names}}' | grep -qx "$PROXY_NAME"; then
      docker start "$PROXY_NAME" >/dev/null
    else
      docker run -d --name "$PROXY_NAME" --restart unless-stopped \
        --network host --user 1000:1000 --group-add "$ROUTER_GID" \
        -e HOME=/tmp -e ROS_DOMAIN_ID="$ROS_DOMAIN_ID" -e ROS_AUTOMATIC_DISCOVERY_RANGE=SUBNET \
        -v /var/run/arduino-router.sock:/var/run/arduino-router.sock \
        -v "$HOME/ros2_ws:/home/arduino/ros2_ws:ro" \
        "$PROXY_IMAGE" \
        bash -lc 'source /opt/ros/jazzy/setup.bash; source /home/arduino/ros2_ws/install/setup.bash; exec ros2 run arduino_router_ros arduino_proxy' >/dev/null
    fi
  fi
else
  # Boards set up from GitHub (setup_workshop.sh) have no proxy image:
  # run the proxy natively from the workspace, and stop it when the simulation stops.
  echo "No $PROXY_IMAGE image: starting the RouterBridge proxy natively."
  if [[ -n "$ROUTER_GID" ]] && ! id -G | tr ' ' '\n' | grep -qx "$ROUTER_GID"; then
    # Added to arduino-router by the installer, but this shell started before that:
    # apply the group to the proxy only, instead of requiring a new login.
    echo "This shell is not in the arduino-router group yet; starting the proxy with 'sg arduino-router'."
    echo "(Log out and back in once to make this permanent.)"
    # sg is setgid, so the loader drops LD_LIBRARY_PATH: source ROS again inside it.
    setsid sg arduino-router -c "exec bash -c 'source /opt/ros/jazzy/setup.bash && source \"\$HOME/ros2_ws/install/setup.bash\" && exec ros2 run arduino_router_ros arduino_proxy'" &
  else
    setsid ros2 run arduino_router_ros arduino_proxy &
  fi
  NATIVE_PROXY=$!
  trap 'kill -INT -- "-$NATIVE_PROXY" 2>/dev/null || true' EXIT
  ros2 launch ventunoq_workshop ventunoq_sim.launch.py
  exit $?
fi
exec ros2 launch ventunoq_workshop ventunoq_sim.launch.py
