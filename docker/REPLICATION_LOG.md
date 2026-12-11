---
venue: IROS
year: 2025
repo: HippoCampusRobotics__uvms
url: https://github.com/HippoCampusRobotics/uvms
commit: 8486f7f
paper: Experimental Open-Source Framework for Underwater Pick-and-Place Studies with Lightweight UVMS – An Extensive Quantitative Analysis
languages: C++, Python
ros: ROS 2 Jazzy
upstream_docker: none
replication_files: CLAUDE.md
base_image: "-"
gpu_required: "no"
data: none
demo: "-"
run_command: "-"
result: not_replicable
result_detail: "private dependencies: uvms_common (needed by 6 of 7 packages), alpha_model and alpha_ctrl live in the private alpha_arm repo (proprietary Alpha 5 arm parameters, access only on proof of owning the arm; README and upstream issue #5), so neither the UVMS controllers nor the simulation can be built or launched"
fixes: "-"
image_size: "-"
build_minutes: 0
work_minutes: 15
date: "2026-12-11"
---

## Summary

The repository is the ROS 2 Jazzy code of the HippoCampus UVMS (BlueROV2 + Reach Alpha 5 arm) trajectory-tracking
and pick-and-place framework. It cannot be built: every package except `uvms_sim` needs `uvms_common`, the UVMS
controller additionally needs `alpha_model` and `alpha_ctrl`, and the simulation launch needs `alpha_ctrl` and
`alpha_model` too. These three packages are in the authors' private `alpha_arm` repository, because the Alpha 5
parameters are proprietary. Logged as `not_replicable`, no Docker image built.

## Repository

- 7 ament_cmake packages: `bluerov_ctrl`, `bluerov_estimation`, `bluerov_trajectory_gen`, `uvms_kinematic_ctrl`,
  `uvms_trajectory_gen`, `uvms_visualization`, `uvms_sim`. One commit at HEAD (8486f7f), 17 commits upstream, only
  `main` (the README's "please use the jazzy branch" refers to a branch that has since been merged/removed).
- Public dependencies via the HippoCampus apt repo (`ros-jazzy-hippo-full`, `ros-jazzy-alpha-msgs`,
  `ros-jazzy-uvms-msgs`; the apt repo and key are online, `Packages` for noble lists them).
- No tests, no recorded data, no Dockerfile.

## Steps

1. Read README: "In order to run the simulation, you will need an additional repository containing the Alpha 5
   model. Since these parameters are proprietary, it is set to private."
2. Dependency scan of the `package.xml` files: `uvms_common` in `bluerov_ctrl`, `bluerov_estimation`,
   `bluerov_trajectory_gen`, `uvms_kinematic_ctrl`, `uvms_trajectory_gen`, `uvms_visualization`; `alpha_model`,
   `alpha_ctrl` in `uvms_kinematic_ctrl`; `uvms_sim/launch/uvms_sim.launch.py` includes launch/config files from
   `alpha_ctrl` and `alpha_model`.
3. Searched for these packages: not in the HippoCampus apt repo (noble `Packages` list), not in the rosdep yaml
   (`hippo_infrastructure/rosdep-jazzy.yaml` only has `alpha_msgs`, `uvms_msgs`), not in any of the ~100 public
   HippoCampusRobotics GitHub repos, not in GitHub code search, and never in the uvms git history (full clone, 17
   commits).
4. Upstream issue #5 ("Build Failure: Missing `uvms_common` Package", closed): the maintainer answered that
   `uvms_common` is in the private `alpha_arm` repo with the Alpha 5 model, accessible on proof of owning an Alpha 5
   manipulator.
5. Considered partial paths: `uvms_sim` alone would only build a gz<->ROS message bridge (its launch still needs the
   private packages); `uvms_kinematic_ctrl/scripts/manipulator_kinematics.py` is an unused numpy IK helper with no
   entry point. Neither exercises the paper's method, so no Docker image was built. Rewriting `uvms_common` from
   its call sites (param helpers, pose-to-pose trajectory, quartic solver) would be a re-implementation, and the
   UVMS controller would still lack the proprietary Alpha 5 model.

## Result

Not replicable. No build, no demo output.

## How to reproduce

```bash
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/HippoCampusRobotics__uvms.git
cd HippoCampusRobotics__uvms
grep -l uvms_common */package.xml        # 6 packages need the private uvms_common
grep -n "alpha_ctrl\|alpha_model" uvms_sim/launch/uvms_sim.launch.py
```

With access to the private `alpha_arm` repository (from the authors), the build would be: Ubuntu 24.04 +
ROS 2 Jazzy, add the HippoCampus apt source, `apt install ros-jazzy-hippo-full`, put `alpha_arm` and this repo in a
workspace, `colcon build`, then the two `ros2 launch` commands from the README.

## Limitations / notes

- The paper's experiments are on real hardware (BlueROV2 + Alpha 5 in a tank, with motion capture); even with the
  private package only the Gazebo simulation path could be reproduced.
- Only `CLAUDE.md` was added to the repository.
