from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node


def generate_launch_description() -> LaunchDescription:
    device_arg = DeclareLaunchArgument(
        "device", default_value="/dev/video0", description="Video device path"
    )
    width_arg = DeclareLaunchArgument(
        "image_width", default_value="1280", description="Image width in pixels"
    )
    height_arg = DeclareLaunchArgument(
        "image_height", default_value="720", description="Image height in pixels"
    )
    fps_arg = DeclareLaunchArgument(
        "framerate", default_value="30", description="Capture framerate"
    )
    pixel_format_arg = DeclareLaunchArgument(
        "pixel_format",
        default_value="mjpeg2rgb",
        description="Pixel format supported by usb_cam",
    )

    usb_cam_node = Node(
        package="usb_cam",
        executable="usb_cam_node_exe",
        name="usb_cam",
        output="screen",
        parameters=[
            {
                "video_device": LaunchConfiguration("device"),
                "image_width": LaunchConfiguration("image_width"),
                "image_height": LaunchConfiguration("image_height"),
                "framerate": LaunchConfiguration("framerate"),
                "pixel_format": LaunchConfiguration("pixel_format"),
            }
        ],
    )

    return LaunchDescription(
        [
            device_arg,
            width_arg,
            height_arg,
            fps_arg,
            pixel_format_arg,
            usb_cam_node,
        ]
    )
