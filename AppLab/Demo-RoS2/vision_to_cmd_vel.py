"""Drive the Gazebo demo while Edge Impulse reports a detection.

Run this as a ROS 2 Python node on the VENTUNO Q Linux processor, not from
Arduino App Lab's App.run() loop. The Gazebo host and VENTUNO Q must be on the
same ROS 2 domain. The node stops the simulated vehicle when detections go
stale or this process exits.
"""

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
            Detection2DArray, detections_topic, self.on_detections, 10
        )
        self.timer = self.create_timer(0.1, self.publish_command)
        self.get_logger().info(
            f"Listening on {detections_topic}; sending safe commands on {cmd_topic}"
        )

    def on_detections(self, message):
        for detection in message.detections:
            for result in detection.results:
                hypothesis = result.hypothesis
                label = str(hypothesis.class_id)
                score = float(hypothesis.score)
                label_matches = not self.target_class or label == self.target_class
                if label_matches and score >= self.min_score:
                    self.last_detection_time = time.monotonic()
                    return

    def publish_command(self):
        command = Twist()
        if time.monotonic() - self.last_detection_time <= self.detection_timeout:
            command.linear.x = self.forward_speed
        self.cmd_pub.publish(command)

    def publish_stop(self):
        self.cmd_pub.publish(Twist())


def main(args=None):
    rclpy.init(args=args)
    node = DetectionDrive()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.publish_stop()
        node.destroy_node()
        rclpy.shutdown()


if __name__ == "__main__":
    main()
