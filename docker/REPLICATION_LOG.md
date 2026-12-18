---
venue: ICRA
year: 2025
repo: HippoCampusRobotics__uvms
url: https://github.com/HippoCampusRobotics/uvms
commit: 8486f7f
paper: "Dynamic End Effector Trajectory Tracking for Small-Scale Underwater Vehicle-Manipulator Systems (UVMS): Modeling, Control, and Experimental Validation"
languages: C++, Python
ros: ROS 2 Jazzy
upstream_docker: none
replication_files: CLAUDE.md, Dockerfile, docker/run_demo.sh, docker/run_scripts.py
base_image: ros:jazzy-ros-base
gpu_required: "no"
data: none
demo: "plumbing only: builds uvms_sim (only package with public deps), reports the private packages blocking the other 6, runs the 4 bundled numpy/matplotlib control studies headless"
run_command: docker build --progress=plain -t osrr/hippocampusrobotics__uvms:demo . && docker run --rm --cpus=3 -e NVIDIA_VISIBLE_DEVICES=void -e ROS_DOMAIN_ID=83 --name osrr_uvms osrr/hippocampusrobotics__uvms:demo
result: not_replicable
result_detail: "controller, trajectory, estimation and visualization packages (6/7) need private uvms_common / alpha_model / alpha_ctrl, and the simulation needs private alpha_sim (Alpha 5 parameters proprietary, access only on proof of ownership); plumbing check PASS: uvms_sim builds against the public HippoCampus apt packages, 4/4 bundled Python studies (activation, ellipse, SVD filtering, weighted regularization) run headless, 16 figures, no NaN"
fixes: none to upstream code; HippoCampus apt source added in Dockerfile; scripts run with Agg backend via runpy and plt.show stubbed
image_size: 2.73 GB
build_minutes: 3
work_minutes: 40
date: "2026-12-18"
---

## Summary

The repository is the ROS 2 Jazzy code of the paper's UVMS end-effector trajectory tracking framework
(BlueROV2 + Reach Alpha 5). Its core packages cannot be built by anyone outside the lab: every package except
`uvms_sim` depends on `uvms_common`, and the controller (`uvms_kinematic_ctrl`) additionally on `alpha_model` and
`alpha_ctrl`; the simulation (`uvms_sim` launch + URDF) includes `alpha_sim`. None of these are on GitHub
(HippoCampusRobotics org, 404) or in the HippoCampus apt repository; the README states the Alpha 5 repository is
private and access is given only on proof of owning the arm. The paper's results are also tank experiments with
the real robot. Result: `not_replicable`. A plumbing image was built anyway: it installs ROS 2 Jazzy plus the
public HippoCampus packages, builds `uvms_sim`, reports the blocking packages, and runs the four bundled
standalone Python studies of the control ingredients headless.

## Repository

- 7 colcon packages: `uvms_kinematic_ctrl` (paper's task-priority kinematic controller, ~4.3 k lines C++),
  `uvms_trajectory_gen`, `bluerov_trajectory_gen`, `bluerov_ctrl`, `bluerov_estimation`, `uvms_visualization`,
  `uvms_sim`. No Dockerfile, no tests runnable (the one C++ test has hard-coded author paths into `alpha_model`).
- README: Ubuntu 24.04 / ROS 2 Jazzy, `apt install ros-jazzy-hippo-full`, "please use the jazzy branch"
  (remote `jazzy` is 23 commits ahead of `main`, adds pick-and-place nodes and CAD files; same private deps).
  This replication used `main` at 8486f7f as checked out.
- `uvms_kinematic_ctrl/scripts/`: `test_activation.py` (cosine activation functions for inequality tasks),
  `test_ellipse.py` (point-to-ellipse distance via quartic roots), `test_svd_filtering.py` (2-link arm tracking
  with SVD/bell-function singularity filtering), `plot_weighted_regularization_comparison.py` (continuous
  task-priority inverse with activation and joint weighting), `manipulator_kinematics.py` (library, no main).

## Steps

1. Dependency audit: `package.xml`/`CMakeLists.txt` require `uvms_common` (6 packages), `alpha_model`,
   `alpha_ctrl` (`uvms_kinematic_ctrl`), `alpha_sim` (URDF xacro), `alpha_ctrl`/`alpha_model` launch files in
   `uvms_sim.launch.py`. `gh api repos/HippoCampusRobotics/{uvms_common,alpha_model,alpha_ctrl,alpha_sim}` -> 404;
   the apt repo (`repositories.hippocampus-robotics.net/ubuntu noble`) lists 28 packages, none of them.
   Re-implementing `uvms_common` + `alpha_model` (Alpha 5 kinematics/dynamics, whose parameters are proprietary)
   would be a guess at unknown APIs and parameters and would not reproduce the paper, so not attempted.
2. Dockerfile on `ros:jazzy-ros-base`: added the HippoCampus apt key/source, installed `hippo_msgs`,
   `hippo_control_msgs`, `alpha_msgs`, `uvms_msgs`, `hippo_common`, `ros_gz_bridge`, gz vendor packages, numpy/
   scipy/matplotlib. `colcon build --parallel-workers 3 --packages-select uvms_sim` (MAKEFLAGS=-j3): finished in
   25 s. Image 2.73 GB, build ~3 min. All containers ran with `--cpus=3` and `-e NVIDIA_VISIBLE_DEVICES=void`.
3. `docker/run_demo.sh`: first run failed with `AMENT_TRACE_SETUP_FILES: unbound variable` (`set -u` before
   sourcing ROS setup); moved `set -u` after sourcing. Second run PASS (9 s), as non-root user `demo`.

## Result

```
[demo] step 1: uvms_sim install
[demo] uvms_sim built: /ws/install/uvms_sim/lib/uvms_sim/bridge
[demo] step 2: other packages (expected to be blocked by private deps)
[demo]   bluerov_ctrl: blocked, missing uvms_common
[demo]   bluerov_estimation: blocked, missing uvms_common
[demo]   bluerov_trajectory_gen: blocked, missing uvms_common
[demo]   uvms_trajectory_gen: blocked, missing uvms_common
[demo]   uvms_visualization: blocked, missing uvms_common
[demo]   uvms_kinematic_ctrl: blocked, missing alpha_model
[demo] step 3: bundled analysis scripts
[scripts] test_activation: OK (2 figures, 3 curves, 0 with NaN/Inf)
[scripts] test_ellipse: OK (2 figures, 202 curves, 0 with NaN/Inf)
[scripts] test_svd_filtering: OK (7 figures, 65 curves, 0 with NaN/Inf)
[scripts] plot_weighted_regularization_comparison: OK (5 figures, 81 curves, 0 with NaN/Inf)
[scripts] figures written to /out
[demo] 6/6 controller packages blocked by private dependencies (paper method not runnable)
[demo] RESULT: PASS (plumbing only)
```

(`uvms_kinematic_ctrl` also needs `uvms_common` and `alpha_ctrl`; CMake stops at the first missing package.)
`test_svd_filtering.py` and `test_ellipse.py` print many debug lines (`[[0 0] [0 0]]`, `dist: ...`).
The figures look as intended (e.g. 2-link arm tracking traj vs filtered, joint/task velocities vs activation
value for several weights); there is no reference to compare them with numerically.

## How to reproduce

```bash
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/HippoCampusRobotics__uvms.git
cd HippoCampusRobotics__uvms
docker build --progress=plain -t osrr/hippocampusrobotics__uvms:demo .
mkdir -p out && chmod 777 out
docker run --rm --cpus=3 -e NVIDIA_VISIBLE_DEVICES=void -e ROS_DOMAIN_ID=83 --name osrr_uvms \
    -v "$PWD/out:/out" -e DEMO_OUTPUT_DIR=/out osrr/hippocampusrobotics__uvms:demo
```

With access to the private packages (`uvms_common`, `alpha_model`, `alpha_ctrl`, `alpha_sim`), clone them next to
this repo in `/ws/src` and `colcon build` the whole workspace, plus `ros-jazzy-hippo-full` for `hippo_sim`.

## Limitations / notes

- The paper's method (task-priority kinematic control + dynamic compensation, end-effector tracking) and its
  experiments (real BlueROV2 + Alpha 5 in a tank) cannot be run: private code and proprietary arm parameters,
  plus specific hardware. Nothing of the paper's numbers was checked.
- The four Python scripts are toy studies (2-DoF arm, synthetic Jacobians), not the paper's controller.
- `hippo_sim` / Gazebo were not installed (useless without `alpha_sim`). CPU only; no GPU needed.
- Tested on `main`; the README recommends the `jazzy` branch, which has the same private dependencies.

## Reviewer note (main session, 2026-12-18)

Checked:
- uvms_common, alpha_model, alpha_ctrl and alpha_sim all return 404 under github.com/HippoCampusRobotics.
- Six package.xml files depend on them: uvms_kinematic_ctrl, uvms_trajectory_gen, uvms_visualization, bluerov_ctrl, bluerov_estimation and bluerov_trajectory_gen.
- README.md:77-78 says the Alpha 5 model is private, with access only on proof of ownership.
- Only untracked files were added to the repo.

not_replicable is confirmed: the paper's controller cannot be built, and its results are from real-robot tank experiments. The bundled toy studies are only a plumbing check, so there is no PR.
