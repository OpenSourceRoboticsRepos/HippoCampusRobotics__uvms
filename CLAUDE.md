# CLAUDE.md

## What this is

ROS 2 (Jazzy, Ubuntu 24.04) end-effector trajectory tracking framework for a small underwater
vehicle-manipulator system (BlueROV2 + Reach Robotics Alpha 5 arm) from Trekel et al., "Dynamic End Effector
Trajectory Tracking for Small-Scale Underwater Vehicle-Manipulator Systems (UVMS): Modeling, Control, and
Experimental Validation", ICRA 2025 (HippoCampus Robotics, TU Hamburg). The README says to use the `jazzy`
branch; this checkout is `main` (8486f7f).

## Layout (colcon packages)

- `uvms_kinematic_ctrl/` - the paper's kinematic task-priority controller (`src/kin_ctrl.cpp`: continuous
  task-priority inverse with activation values, SVD-based singularity filtering / weighted regularization;
  `src/kinematics.cpp`: UVMS forward kinematics/Jacobians on top of `alpha_model`), nodes
  `uvms_kin_ctrl_node*`, `estimation_drift_watchdog_node`, top-level launch files
  (`top_uvms_sim_complete.launch.py`, ...), `config/ctrl_params.yaml`, `test/test_kinematics.cpp`
  (hard-coded author paths), `scripts/*.py` (standalone numpy/matplotlib studies: activation functions,
  ellipse distance, SVD filtering on a 2-link arm, weighted regularization comparison, a Python manipulator IK).
- `uvms_trajectory_gen/`, `bluerov_trajectory_gen/` - end-effector / vehicle trajectory generators.
- `bluerov_ctrl/` - vehicle velocity control (PID / model-based twist control, manipulator compensation,
  pose control module).
- `bluerov_estimation/` - Kalman filter for vehicle velocity.
- `uvms_visualization/` - RViz markers.
- `uvms_sim/` - Gazebo (gz-sim) bridge `static_bridge.cpp`, launch files, URDF xacro of the UVMS.

## Dependencies

Public (HippoCampus apt repo `repositories.hippocampus-robotics.net`, noble): `hippo_common`, `hippo_msgs`,
`hippo_control_msgs`, `alpha_msgs`, `uvms_msgs`, `hippo_sim`. **Private / unavailable**: `uvms_common`
(param/rotation/ROS-param utils, quartic solver, pose-to-pose trajectory; needed by every package except
`uvms_sim`), `alpha_model`, `alpha_ctrl`, `alpha_sim` (Alpha 5 model; README: "parameters are proprietary ...
set to private"). So only `uvms_sim` builds; the controller and the simulation cannot run.

## Build / run (upstream)

```bash
sudo apt install ros-jazzy-hippo-full    # after adding the HippoCampus apt source
colcon build
ros2 launch uvms_sim uvms_sim.launch.py vehicle_name:=klopsi00
ros2 launch uvms_kinematic_ctrl top_uvms_sim_complete.launch.py vehicle_name:=klopsi00
```

## Docker (replication)

`Dockerfile` (root, added): `ros:jazzy-ros-base` + public HippoCampus apt packages + gz vendor packages;
builds `uvms_sim` only (`colcon --parallel-workers 3`, `MAKEFLAGS=-j3`); runs as user `demo`.
`docker/run_demo.sh` (CMD) checks the `uvms_sim` install, runs `cmake` on the other six packages and reports the
missing private packages, then runs the four `uvms_kinematic_ctrl/scripts` studies headless through
`docker/run_scripts.py` (Agg backend, figures saved to `$DEMO_OUTPUT_DIR` or a temp dir, NaN/Inf check),
ending with `[demo] RESULT: PASS (plumbing only)`.

```bash
docker build --progress=plain -t osrr/hippocampusrobotics__uvms:demo .
docker run --rm --cpus=3 -e NVIDIA_VISIBLE_DEVICES=void -e ROS_DOMAIN_ID=83 --name osrr_uvms \
    osrr/hippocampusrobotics__uvms:demo
```
