from setuptools import setup

package_name = "usb_cam_bringup"

setup(
    name=package_name,
    version="0.1.0",
    packages=[package_name],
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
        ("share/" + package_name + "/launch", ["usb_cam_bringup/launch/usb_cam.launch.py"]),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="Yan Figueiras",
    maintainer_email="yanfigueiras@gmail.com",
    description="Launch utilities for USB cameras using the ros2 usb_cam driver.",
    license="MIT",
    tests_require=["pytest"],
    entry_points={},
)
