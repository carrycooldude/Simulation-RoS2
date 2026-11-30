#!/usr/bin/env python3
"""Save labeled RGB frames from the VENTUNO Q Gazebo camera for Edge Impulse."""
import argparse, os, time
import cv2, numpy as np, rclpy
from rclpy.node import Node
from rclpy.qos import qos_profile_sensor_data
from sensor_msgs.msg import Image

class FrameCapture(Node):
    def __init__(self, label, count, interval, output):
        super().__init__("gazebo_frame_capture")
        self.label, self.count, self.interval = label, count, interval
        self.output = os.path.expanduser(output)
        self.saved, self.last_saved = 0, 0.0
        os.makedirs(self.output, exist_ok=True)
        self.subscription = self.create_subscription(Image, "/camera", self.on_image, qos_profile_sensor_data)
        self.get_logger().info(f"Saving {count} '{label}' frames from /camera to {self.output}")

    def on_image(self, msg):
        now = time.monotonic()
        if self.saved >= self.count or now - self.last_saved < self.interval:
            return
        if msg.encoding not in ("rgb8", "bgr8"):
            self.get_logger().error(f"Unsupported encoding: {msg.encoding}")
            return
        pixels = np.frombuffer(msg.data, dtype=np.uint8)
        rows = pixels.reshape(msg.height, msg.step)[:, :msg.width * 3]
        image = rows.reshape(msg.height, msg.width, 3)
        if msg.encoding == "rgb8":
            image = cv2.cvtColor(image, cv2.COLOR_RGB2BGR)
        path = os.path.join(self.output, f"{self.label}_{self.saved + 1:03d}_{time.time_ns()}.jpg")
        if not cv2.imwrite(path, image, [cv2.IMWRITE_JPEG_QUALITY, 92]):
            self.get_logger().error(f"Could not write {path}")
            return
        self.saved += 1
        self.last_saved = now
        self.get_logger().info(f"Saved {self.saved}/{self.count}: {path}")
        if self.saved == self.count:
            self.get_logger().info("Capture complete")
            rclpy.shutdown()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--label", required=True, choices=("clear", "obstacle"))
    parser.add_argument("--count", type=int, default=30)
    parser.add_argument("--interval", type=float, default=0.5)
    parser.add_argument("--output", default="~/ros2_ws/datasets/edgeimpulse")
    args = parser.parse_args()
    if args.count < 1 or args.interval < 0:
        parser.error("--count must be positive and --interval cannot be negative")
    rclpy.init()
    node = FrameCapture(args.label, args.count, args.interval, os.path.join(args.output, args.label))
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()

if __name__ == "__main__":
    main()
