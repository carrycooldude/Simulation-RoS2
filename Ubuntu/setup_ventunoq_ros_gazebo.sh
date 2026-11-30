#!/usr/bin/env bash
set -euo pipefail

if [[ "$(dpkg --print-architecture)" != "arm64" ]] || ! grep -q 'VERSION_CODENAME=noble' /etc/os-release; then
  echo "Expected Ubuntu 24.04 Noble on arm64; stopping." >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y curl software-properties-common
sudo add-apt-repository -y universe
ROS_APT_SOURCE_VERSION="$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/ros-infrastructure/ros-apt-source/releases/latest | awk -F/ '{print $NF}')"
CODENAME="$(awk -F= '$1=="VERSION_CODENAME" {print $2}' /etc/os-release)"
curl -fsSL -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/$ROS_APT_SOURCE_VERSION/ros2-apt-source_$ROS_APT_SOURCE_VERSION.${CODENAME}_all.deb"
sudo dpkg -i /tmp/ros2-apt-source.deb
sudo install -d -m 0755 /usr/share/keyrings
sudo curl -fsSL https://packages.osrfoundation.org/gazebo.gpg -o /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable $CODENAME main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null
sudo apt-get update
sudo apt-get install -y \
  ros-jazzy-ros-base ros-jazzy-ros-gz-bridge ros-jazzy-ros-gz-image \
  ros-jazzy-vision-msgs ros-jazzy-diagnostic-msgs ros-jazzy-diagnostic-updater \
  python3-colcon-common-extensions python3-opencv python3-numpy \
  python3-pip python3-pyaudio ros-dev-tools git \
  gz-sim8-cli gz-tools2 libgz-sim8-plugins \
  libgz-physics7-dartsim libgz-physics7-bullet libgz-rendering8-ogre2

OGRE_MEDIA="$HOME/ros-rendering-vendor/opt/ros/jazzy/opt/gz_rendering_vendor/share/gz/gz-rendering8/ogre2/media"
if [[ ! -d "$OGRE_MEDIA/Hlms/Unlit/GLSL" ]]; then
  mkdir -p "$HOME/.cache/ros-rendering-vendor"
  (cd "$HOME/.cache/ros-rendering-vendor" && apt-get download ros-jazzy-gz-rendering-vendor)
  dpkg-deb -x "$HOME/.cache/ros-rendering-vendor"/ros-jazzy-gz-rendering-vendor_*.deb "$HOME/ros-rendering-vendor"
fi

python3 -m pip install --user --break-system-packages edge_impulse_linux
if ! grep -Fq 'source /opt/ros/jazzy/setup.bash' "$HOME/.bashrc"; then
  echo 'source /opt/ros/jazzy/setup.bash' >> "$HOME/.bashrc"
fi

WS="$HOME/ros2_ws"
PKG="$WS/src/ventunoq_workshop"
mkdir -p "$WS/src" "$PKG/launch" "$PKG/worlds" "$PKG/resource" "$PKG/ventunoq_workshop"
if [[ ! -d "$WS/src/edgeimpulse-ros/.git" ]]; then
  git clone --depth 1 https://github.com/edgeimpulse/edgeimpulse-ros.git "$WS/src/edgeimpulse-ros"
fi

curl -fsSL https://raw.githubusercontent.com/gazebosim/gz-sim/gz-sim8/examples/worlds/diff_drive.sdf -o "$PKG/worlds/ventuno_q_diff_drive.sdf"
python3 - "$PKG/worlds/ventuno_q_diff_drive.sdf" <<'PY'
import sys
import xml.etree.ElementTree as ET
path = sys.argv[1]
tree = ET.parse(path)
root = tree.getroot()
world = root.find("world")
if world is None:
    raise SystemExit("Downloaded world has no world element")
if not any(plugin.get("filename") == "gz-sim-sensors-system" for plugin in world.findall("plugin")):
    plugin = ET.Element("plugin", {"filename": "gz-sim-sensors-system", "name": "gz::sim::systems::Sensors"})
    ET.SubElement(plugin, "render_engine").text = "ogre2"
    world.insert(4, plugin)
chassis = world.find("./model[@name='vehicle_blue']/link[@name='chassis']")
if chassis is None:
    raise SystemExit("Downloaded world has no vehicle_blue chassis")
if chassis.find("./sensor[@name='front_camera']") is None:
    sensor = ET.SubElement(chassis, "sensor", {"name": "front_camera", "type": "camera"})
    ET.SubElement(sensor, "pose").text = "0.7 0 0.45 0 0 0"
    ET.SubElement(sensor, "always_on").text = "1"
    ET.SubElement(sensor, "update_rate").text = "5"
    ET.SubElement(sensor, "visualize").text = "true"
    ET.SubElement(sensor, "topic").text = "camera"
    camera = ET.SubElement(sensor, "camera")
    ET.SubElement(camera, "horizontal_fov").text = "1.047"
    image = ET.SubElement(camera, "image")
    ET.SubElement(image, "width").text = "320"
    ET.SubElement(image, "height").text = "240"
    ET.SubElement(image, "format").text = "R8G8B8"
    clip = ET.SubElement(camera, "clip")
    ET.SubElement(clip, "near").text = "0.1"
    ET.SubElement(clip, "far").text = "50"
ET.indent(tree, space="  ")
tree.write(path, encoding="utf-8", xml_declaration=True)
PY

cat > "$PKG/package.xml" <<'EOF'
<?xml version="1.0"?>
<package format="3">
  <name>ventunoq_workshop</name>
  <version>0.1.0</version>
  <description>VENTUNO Q ROS 2 and Gazebo workshop demo</description>
  <maintainer email="workshop@example.invalid">Workshop</maintainer>
  <license>Apache-2.0</license>
  <buildtool_depend>ament_python</buildtool_depend>
  <exec_depend>rclpy</exec_depend>
  <exec_depend>geometry_msgs</exec_depend>
  <exec_depend>vision_msgs</exec_depend>
  <exec_depend>launch</exec_depend>
  <exec_depend>launch_ros</exec_depend>
  <exec_depend>ament_index_python</exec_depend>
  <exec_depend>ros_gz_bridge</exec_depend>
  <exec_depend>ros_gz_image</exec_depend>
  <export><build_type>ament_python</build_type></export>
</package>
EOF

cat > "$PKG/setup.py" <<'EOF'
import os
from glob import glob
from setuptools import setup
package_name = "ventunoq_workshop"
setup(
    name=package_name,
    version="0.1.0",
    packages=[package_name],
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
        (os.path.join("share", package_name, "launch"), glob("launch/*.launch.py")),
        (os.path.join("share", package_name, "worlds"), glob("worlds/*.sdf")),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    entry_points={"console_scripts": [
        "vision_to_cmd_vel = ventunoq_workshop.vision_to_cmd_vel:main",
    ]},
)
EOF
cat > "$PKG/setup.cfg" <<'EOF'
[develop]
script_dir=$base/lib/ventunoq_workshop
[install]
install_scripts=$base/lib/ventunoq_workshop
EOF
: > "$PKG/resource/ventunoq_workshop"
: > "$PKG/ventunoq_workshop/__init__.py"

cat > "$PKG/ventunoq_workshop/vision_to_cmd_vel.py" <<'EOF'
import time
import rclpy
from geometry_msgs.msg import Twist
from rclpy.node import Node
from vision_msgs.msg import Detection2DArray

class DetectionDrive(Node):
    def __init__(self):
        super().__init__("ventuno_q_detection_drive")
        self.declare_parameter("detections_topic", "/edgeimpulse_detector/detections")
        self.declare_parameter("cmd_vel_topic", "/model/vehicle_blue/cmd_vel")
        self.declare_parameter("target_class", "")
        self.declare_parameter("min_score", 0.6)
        self.declare_parameter("forward_speed", 0.15)
        self.declare_parameter("detection_timeout", 0.7)
        self.target_class = str(self.get_parameter("target_class").value)
        self.min_score = float(self.get_parameter("min_score").value)
        self.forward_speed = float(self.get_parameter("forward_speed").value)
        self.detection_timeout = float(self.get_parameter("detection_timeout").value)
        self.last_detection_time = 0.0
        cmd_topic = str(self.get_parameter("cmd_vel_topic").value)
        detections_topic = str(self.get_parameter("detections_topic").value)
        self.cmd_pub = self.create_publisher(Twist, cmd_topic, 10)
        self.detection_sub = self.create_subscription(
            Detection2DArray, detections_topic, self.on_detections, 10)
        self.timer = self.create_timer(0.1, self.publish_command)
        self.get_logger().info(
            f"Listening on {detections_topic}; rover stops when detections go stale.")

    def on_detections(self, message):
        for detection in message.detections:
            for result in detection.results:
                label = str(result.hypothesis.class_id)
                score = float(result.hypothesis.score)
                if (not self.target_class or label == self.target_class) and score >= self.min_score:
                    self.last_detection_time = time.monotonic()
                    return

    def publish_command(self):
        command = Twist()
        if time.monotonic() - self.last_detection_time <= self.detection_timeout:
            command.linear.x = self.forward_speed
        self.cmd_pub.publish(command)

    def stop(self):
        self.cmd_pub.publish(Twist())

def main(args=None):
    rclpy.init(args=args)
    node = DetectionDrive()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.stop()
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()

if __name__ == "__main__":
    main()
EOF

cat > "$PKG/launch/ventunoq_sim.launch.py" <<'EOF'
import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import ExecuteProcess
from launch_ros.actions import Node

def generate_launch_description():
    workshop_share = get_package_share_directory("ventunoq_workshop")
    world = os.path.join(workshop_share, "worlds", "ventuno_q_diff_drive.sdf")
    server = ExecuteProcess(
        cmd=["gz", "sim", "-s", "-r", "-v", "3", world],
        output="screen")
    bridge = Node(
        package="ros_gz_bridge", executable="parameter_bridge",
        arguments=[
            "/model/vehicle_blue/cmd_vel@geometry_msgs/msg/Twist@gz.msgs.Twist",
            "/model/vehicle_blue/odometry@nav_msgs/msg/Odometry@gz.msgs.Odometry"],
        parameters=[{"qos_overrides./model/vehicle_blue.subscriber.reliability": "reliable"}],
        output="screen")
    camera = Node(
        package="ros_gz_image", executable="image_bridge",
        arguments=["camera"], output="screen")
    controller = Node(
        package="ventunoq_workshop", executable="vision_to_cmd_vel",
        output="screen")
    return LaunchDescription([server, bridge, camera, controller])
EOF

cat > "$HOME/run_ventunoq_sim.sh" <<'EOF'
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
export ROS_DOMAIN_ID=0
export GZ_PARTITION=ventunoq_demo_ros2
exec ros2 launch ventunoq_workshop ventunoq_sim.launch.py
EOF
chmod 700 "$HOME/run_ventunoq_sim.sh"

cat > "$HOME/run_edgeimpulse_detector.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
set +u
source /opt/ros/jazzy/setup.bash
source "$HOME/ros2_ws/install/setup.bash"
set -u
MODEL_PATH="$HOME/model.eim"
if [[ "$#" -gt 0 ]]; then MODEL_PATH="$1"; fi
if [[ ! -f "$MODEL_PATH" ]]; then
  echo "Copy a Linux Edge Impulse .eim model to $MODEL_PATH or pass its path." >&2
  exit 2
fi
chmod +x "$MODEL_PATH"
exec ros2 launch edgeimpulse_ros edgeimpulse_detector.launch.py \
  "model_path:=$MODEL_PATH" image_topic:=/camera image_qos:=sensor_data \
  publish_debug_image:=true
EOF
chmod 700 "$HOME/run_edgeimpulse_detector.sh"

cat > "$HOME/README-Demo-RoS2-sim.md" <<'EOF'
# Demo-RoS2 simulation on VENTUNO Q

The VENTUNO Q runs ROS 2 Jazzy, the Gazebo Harmonic server, ROS/Gazebo bridges, and the Edge Impulse ROS node. The laptop runs only the Gazebo GUI viewer.

1. On the VENTUNO Q, run ~/run_ventunoq_sim.sh.
2. On the laptop, set GZ_PARTITION to ventunoq_demo_ros2 and start the Harmonic GUI client with gz sim -g from the installed gz-harmonic-gui Pixi environment.
3. To enable real Edge Impulse inference, copy a Linux .eim model to ~/model.eim on the VENTUNO Q and run ~/run_edgeimpulse_detector.sh. The simulated front camera publishes /camera; detections on /edgeimpulse_detector/detections command the blue rover. It stops when detections go stale.
4. Without a model, use a manual ROS 2 Twist command to demonstrate the ROS/Gazebo bridge; that is not AI inference.

Gazebo physics and all ROS nodes run on the VENTUNO Q. The NPU is used only if the Edge Impulse model and its runner select a supported NPU backend.
EOF

set +u
source /opt/ros/jazzy/setup.bash
set -u
if [[ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]]; then
  sudo rosdep init
fi
rosdep update
cd "$WS"
rosdep install --from-paths src --ignore-src -r -y --rosdistro jazzy
colcon build --symlink-install --packages-up-to edgeimpulse_ros ventunoq_workshop

echo
echo "ROS 2 Jazzy, Gazebo Harmonic, Edge Impulse ROS, and the workshop launch files are staged."
echo "A Linux .eim model is still required before inference can run."
echo "Start the VENTUNO Q simulation with: ~/run_ventunoq_sim.sh"
