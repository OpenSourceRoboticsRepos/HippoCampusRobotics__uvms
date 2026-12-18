# Replication image for HippoCampusRobotics/uvms (ICRA 2025, Trekel et al.,
# "Dynamic End Effector Trajectory Tracking for Small-Scale UVMS").
#
# What this image can and cannot do:
#   * The controller packages (uvms_kinematic_ctrl, bluerov_ctrl, ...) need
#     uvms_common, alpha_model, alpha_ctrl and alpha_sim, which are private
#     (Alpha 5 arm parameters are proprietary, see README). They cannot be built.
#   * This image installs ROS 2 Jazzy plus the public HippoCampus packages from
#     their apt repository, builds the one package that only has public
#     dependencies (uvms_sim, the Gazebo<->ROS bridge), records which private
#     packages block the rest, and runs the bundled Python analysis scripts of
#     uvms_kinematic_ctrl/scripts headless (figures saved as PNG).
#
# Build:  docker build --progress=plain -t osrr/hippocampusrobotics__uvms:demo .
# Run:    docker run --rm --cpus=3 -e NVIDIA_VISIBLE_DEVICES=void -e ROS_DOMAIN_ID=83 \
#             --name osrr_uvms osrr/hippocampusrobotics__uvms:demo
# Keep figures: add  -v "$PWD/out:/out" -e DEMO_OUTPUT_DIR=/out
FROM ros:jazzy-ros-base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

# HippoCampus apt repository (public pre-built packages, see their docs)
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && install -d /etc/apt/keyrings \
    && curl -fsSL https://repositories.hippocampus-robotics.net/hippo-archive.key \
         -o /etc/apt/keyrings/hippocampus-robotics.asc \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/hippocampus-robotics.asc] https://repositories.hippocampus-robotics.net/ubuntu noble main" \
         > /etc/apt/sources.list.d/hippocampus.list \
    && apt-get update && apt-get install -y --no-install-recommends \
         ros-jazzy-hippo-msgs ros-jazzy-hippo-control-msgs ros-jazzy-alpha-msgs \
         ros-jazzy-uvms-msgs ros-jazzy-hippo-common \
         ros-jazzy-ros-gz-bridge ros-jazzy-gz-plugin-vendor ros-jazzy-gz-sim-vendor \
         ros-jazzy-gz-common-vendor ros-jazzy-gz-msgs-vendor ros-jazzy-gz-math-vendor \
         ros-jazzy-gz-transport-vendor libgflags-dev \
         python3-numpy python3-scipy python3-matplotlib \
    && rm -rf /var/lib/apt/lists/*

ENV WS=/ws MAKEFLAGS=-j3
COPY . /ws/src/uvms
WORKDIR /ws
# Only uvms_sim has exclusively public dependencies.
RUN source /opt/ros/jazzy/setup.bash \
    && colcon build --parallel-workers 3 --packages-select uvms_sim \
         --cmake-args -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
    && rm -rf build log

RUN useradd -m demo && chown -R demo /ws
USER demo
CMD ["bash", "/ws/src/uvms/docker/run_demo.sh"]
