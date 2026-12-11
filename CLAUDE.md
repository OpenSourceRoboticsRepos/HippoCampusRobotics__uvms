# CLAUDE.md

## What this is

HippoCampus Robotics (TUHH) UVMS framework: end-effector trajectory tracking and pick-and-place for a lightweight
underwater vehicle-manipulator system (BlueROV2 + Reach Robotics Alpha 5 arm). Code for Trekel et al. (ICRA 2025,
dynamic EE trajectory tracking) and Bauschmann et al. (IROS 2025, "Experimental Open-Source Framework for
Underwater Pick-and-Place Studies with Lightweight UVMS"). ROS 2 Jazzy / Ubuntu 24.04 / Gazebo (gz-sim vendor
packages), C++ with a little Python.

## Layout (7 ament_cmake packages)

- `bluerov_ctrl/` - vehicle control: velocity control node (twist PID / model-based twist control,
  manipulator compensation), pose control module (position P + skew-symmetric attitude P), estimation drift
  watchdog; launch `top_bluerov_sim_complete.launch.py`, `top_bluerov_complete.launch.py`.
- `bluerov_estimation/` - Kalman filter (`kf.cpp`) for vehicle state.
- `bluerov_trajectory_gen/` - pose-to-pose vehicle trajectory generator node.
- `uvms_kinematic_ctrl/` - the UVMS whole-body kinematic controller (`kin_ctrl.cpp`, `kinematics.cpp`, nodes
  `uvms_kin_ctrl_node*.cpp` incl. configuration-space variant), launch `top_uvms_sim_complete.launch.py`,
  `top_uvms_decoupled_*`; `scripts/manipulator_kinematics.py` is a standalone, unused numpy IK helper (no driver).
- `uvms_trajectory_gen/` - end-effector trajectory generation (incl. initial start-up node).
- `uvms_visualization/` - RViz markers.
- `uvms_sim/` - Gazebo spawn/launch for the UVMS, URDF models, `static_bridge.cpp` (gz <-> ROS bridge).

## Dependencies

- Public, via the HippoCampus apt repo (`repositories.hippocampus-robotics.net/ubuntu noble main`, rosdep yaml in
  `hippo_infrastructure`): `ros-jazzy-hippo-full` (hippo_common, hippo_msgs, hippo_control_msgs, hippo_sim, ...),
  `ros-jazzy-alpha-msgs`, `ros-jazzy-uvms-msgs`.
- **Private (not available):** `uvms_common` (param utils, rotation utils, pose_to_pose_trajectory, quartic solver;
  needed by every package except `uvms_sim`), `alpha_model` (Alpha 5 kinematics/dynamics parameters, base TF
  config), `alpha_ctrl` (joint kinematic control interface, Alpha sim interface launch). All live in the private
  `alpha_arm` repository; maintainers grant access only on proof of owning an Alpha 5 arm (README and GitHub
  issue #5).

## Build / run (upstream)

```bash
sudo apt install ros-jazzy-hippo-full          # after adding the HippoCampus apt source
# + the private alpha_arm repo in the workspace
colcon build
ros2 launch uvms_sim uvms_sim.launch.py vehicle_name:=klopsi00
ros2 launch uvms_kinematic_ctrl top_uvms_sim_complete.launch.py vehicle_name:=klopsi00
```

## Docker (replication)

None: the replication was stopped as `not_replicable` because `uvms_common`, `alpha_model` and `alpha_ctrl` are
private, so neither the controllers nor the UVMS simulation can be built or launched. See the log
`IROS/2025/HippoCampusRobotics__uvms.md` in the replication repository.
