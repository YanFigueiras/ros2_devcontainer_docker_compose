from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node
def generate_launch_description() -> LaunchDescription:
    fcu_arg = DeclareLaunchArgument(
        "fcu_url",
        default_value="udp://:14540@127.0.0.1:14557",
        description="MAVLink FCU endpoint (see mavros docs).",
    )
    gcs_arg = DeclareLaunchArgument(
        "gcs_url",
        default_value="",
        description="Optional upstream GCS endpoint.",
    )
    frame_arg = DeclareLaunchArgument(
        "frame_id",
        default_value="map",
        description="Frame ID used by MAVROS.",
    )
    param_file_arg = DeclareLaunchArgument(
        "param_file",
        default_value="package://mavros_bringup/config/mavros_params.yaml",
        description="Default mavros parameter file.",
    )

    mavros_node = Node(
        package="mavros",
        executable="mavros_node",
        name="mavros",
        output="screen",
        parameters=[
            LaunchConfiguration("param_file"),
            {"fcu_url": LaunchConfiguration("fcu_url")},
            {"gcs_url": LaunchConfiguration("gcs_url")},
            {"frame_id": LaunchConfiguration("frame_id")},
        ],
    )

    return LaunchDescription([fcu_arg, gcs_arg, frame_arg, param_file_arg, mavros_node])
