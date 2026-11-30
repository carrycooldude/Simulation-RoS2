"""Gate ROS velocity commands with Edge Impulse camera classifications."""
import time

import rclpy
from geometry_msgs.msg import Twist
from rclpy.node import Node
from vision_msgs.msg import Classification


class ClassificationDrive(Node):
    """Forward fresh ROS commands to Gazebo only when the path is clear."""

    def __init__(self):
        super().__init__('ventunoq_classification_drive')
        self.declare_parameter('classification_topic', '/edgeimpulse_detector/classification')
        self.declare_parameter('command_topic', '/workshop/cmd_vel')
        self.declare_parameter('cmd_vel_topic', '/model/vehicle_blue/cmd_vel')
        self.declare_parameter('obstacle_class', 'obstacle')
        self.declare_parameter('clear_class', 'clear')
        self.declare_parameter('min_score', 0.55)
        self.declare_parameter('max_linear_speed', 0.25)
        self.declare_parameter('max_angular_speed', 0.8)
        self.declare_parameter('classification_timeout', 1.0)
        self.declare_parameter('command_timeout', 0.6)

        self.obstacle_class = str(self.get_parameter('obstacle_class').value)
        self.clear_class = str(self.get_parameter('clear_class').value)
        self.min_score = float(self.get_parameter('min_score').value)
        self.max_linear_speed = float(self.get_parameter('max_linear_speed').value)
        self.max_angular_speed = float(self.get_parameter('max_angular_speed').value)
        self.classification_timeout = float(
            self.get_parameter('classification_timeout').value)
        self.command_timeout = float(self.get_parameter('command_timeout').value)
        self.last_result_time = 0.0
        self.last_command_time = 0.0
        self.command = Twist()
        self.state = 'unknown'

        classification_topic = str(
            self.get_parameter('classification_topic').value)
        command_topic = str(self.get_parameter('command_topic').value)
        cmd_vel_topic = str(self.get_parameter('cmd_vel_topic').value)
        self.cmd_pub = self.create_publisher(Twist, cmd_vel_topic, 10)
        self.classification_sub = self.create_subscription(
            Classification, classification_topic, self.on_classification, 10)
        self.command_sub = self.create_subscription(
            Twist, command_topic, self.on_command, 10)
        self.timer = self.create_timer(0.05, self.publish_command)
        self.get_logger().info(
            f'Listening on {command_topic} and {classification_topic}; forwarding '
            f'fresh commands only for clear scenes (caps {self.max_linear_speed:.2f} '
            f'm/s and {self.max_angular_speed:.2f} rad/s).')

    def on_command(self, message):
        self.command = Twist()
        self.command.linear.x = max(
            -self.max_linear_speed,
            min(self.max_linear_speed, float(message.linear.x)))
        self.command.angular.z = max(
            -self.max_angular_speed,
            min(self.max_angular_speed, float(message.angular.z)))
        self.last_command_time = time.monotonic()

    def on_classification(self, message):
        scores = {str(item.class_id): float(item.score)
                  for item in message.results}
        obstacle_score = scores.get(self.obstacle_class, 0.0)
        clear_score = scores.get(self.clear_class, 0.0)
        if obstacle_score >= self.min_score:
            new_state, score = 'obstacle', obstacle_score
        elif clear_score >= self.min_score:
            new_state, score = 'clear', clear_score
        else:
            new_state = 'unknown'
            score = max(scores.values(), default=0.0)

        self.last_result_time = time.monotonic()
        if new_state != self.state:
            self.get_logger().info(
                f'Classification state: {new_state} ({score:.3f})')
            self.state = new_state

    def publish_command(self):
        output = Twist()
        now = time.monotonic()
        perception_fresh = now - self.last_result_time <= self.classification_timeout
        command_fresh = now - self.last_command_time <= self.command_timeout
        if perception_fresh and self.state == 'clear' and command_fresh:
            output = self.command
        self.cmd_pub.publish(output)

    def stop(self):
        self.cmd_pub.publish(Twist())


def main(args=None):
    rclpy.init(args=args)
    node = ClassificationDrive()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.stop()
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()


if __name__ == '__main__':
    main()
