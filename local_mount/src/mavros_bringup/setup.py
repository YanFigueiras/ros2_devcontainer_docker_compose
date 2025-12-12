from setuptools import setup

package_name = "mavros_bringup"

setup(
    name=package_name,
    version="0.1.0",
    packages=[package_name],
    data_files=[
        ("share/ament_index/resource_index/packages", ["resource/" + package_name]),
        ("share/" + package_name, ["package.xml"]),
        ("share/" + package_name + "/launch", ["mavros_bringup/launch/mavros_bridge.launch.py"]),
        ("share/" + package_name + "/config", ["mavros_bringup/config/mavros_params.yaml"]),
    ],
    install_requires=["setuptools"],
    zip_safe=True,
    maintainer="Yan Figueiras",
    maintainer_email="yanfigueiras@gmail.com",
    description="Launch helpers to start MAVROS bridges.",
    license="MIT",
    tests_require=["pytest"],
    entry_points={},
)
