"""Run VENTUNO Q Gazebo with Arduino ROS commands and Edge Impulse safety."""
import os

from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import ExecuteProcess
from launch_ros.actions import Node


def generate_launch_description():
    """Start the board simulation and ROS perception/control nodes."""
    workshop_share = get_package_share_directory('ventunoq_workshop')
    world = os.path.join(workshop_share, 'worlds', 'ventuno_q_diff_drive.sdf')
    model_path = os.environ.get(
        'VENTUNOQ_EI_MODEL',
        '/home/arduino/ros2_ws/models/edgeimpulse/ventunoq_obstacle_cpu.eim')

    server = ExecuteProcess(
        cmd=['gz', 'sim', '-s', '-r', '-v', '3', world],
        output='screen')
    bridge = Node(
        package='ros_gz_bridge',
        executable='parameter_bridge',
        arguments=[
            '/model/vehicle_blue/cmd_vel@geometry_msgs/msg/Twist@gz.msgs.Twist',
            '/model/vehicle_blue/odometry@nav_msgs/msg/Odometry@gz.msgs.Odometry',
        ],
        parameters=[{
            'qos_overrides./model/vehicle_blue.subscriber.reliability': 'reliable',
        }],
        output='screen')
    camera = Node(
        package='ros_gz_image',
        executable='image_bridge',
        arguments=['camera'],
        output='screen')
    detector = Node(
        package='edgeimpulse_ros',
        executable='edgeimpulse_detector',
        name='edgeimpulse_detector',
        parameters=[{
            'model_path': model_path,
            'image_topic': '/camera',
            'image_transport': 'raw',
            'image_qos': 'sensor_data',
            'publish_debug_image': True,
        }],
        output='screen')
    controller = Node(
        package='ventunoq_workshop',
        executable='vision_to_cmd_vel',
        name='ventunoq_classification_drive',
        parameters=[{
            'classification_topic': '/edgeimpulse_detector/classification',
            'command_topic': '/workshop/cmd_vel',
            'cmd_vel_topic': '/model/vehicle_blue/cmd_vel',
            'obstacle_class': 'obstacle',
            'clear_class': 'clear',
            'min_score': 0.55,
            'max_linear_speed': 0.25,
            'max_angular_speed': 0.8,
            'classification_timeout': 1.0,
            'command_timeout': 0.6,
        }],
        output='screen')
    return LaunchDescription([server, bridge, camera, detector, controller])
