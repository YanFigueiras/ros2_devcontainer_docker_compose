from launch import LaunchDescription
from launch_ros.actions import Node


def generate_launch_description() -> LaunchDescription:
    return LaunchDescription(
        [
            Node(
                package="demo_nodes_cpp",
                executable="talker",
                name="demo_talker",
                output="screen",
                parameters=[{"use_sim_time": False}],
            )
        ]
    )
