#!/usr/bin/env bash
# Headless check of HippoCampusRobotics/uvms inside the replication image.
#  1. uvms_sim (public deps only) was built at image build time: check its install.
#  2. Try to configure the remaining packages and report the private packages
#     (uvms_common, alpha_model, alpha_ctrl) that block them.
#  3. Run the bundled Python analysis scripts (activation functions, SVD
#     filtering / singularity-robust inverse, ellipse distance, weighted
#     regularization of the task-priority inverse) headless.
# shellcheck disable=SC1091
source /opt/ros/jazzy/setup.bash
# shellcheck disable=SC1091
source /ws/install/setup.bash
set -u
SRC=/ws/src/uvms
pass=1

echo "[demo] step 1: uvms_sim install"
if [ -x /ws/install/uvms_sim/lib/uvms_sim/bridge ] && ros2 pkg prefix uvms_sim >/dev/null; then
    echo "[demo] uvms_sim built: $(ros2 pkg prefix uvms_sim)/lib/uvms_sim/bridge"
else
    echo "[demo] uvms_sim missing"; pass=0
fi

echo "[demo] step 2: other packages (expected to be blocked by private deps)"
BLD=$(mktemp -d)
blocked=0
for pkg in bluerov_ctrl bluerov_estimation bluerov_trajectory_gen uvms_trajectory_gen uvms_visualization uvms_kinematic_ctrl; do
    if cmake -S "$SRC/$pkg" -B "$BLD/$pkg" >"$BLD/$pkg.log" 2>&1; then
        echo "[demo]   $pkg: configures"
    else
        missing=$(grep -oE 'find_package\(\) for "?[A-Za-z_]+|package configuration file provided by "[A-Za-z_]+"' "$BLD/$pkg.log" \
                  | grep -oE '[A-Za-z_]+"?$' | tr -d '"' | sort -u | paste -sd, -)
        echo "[demo]   $pkg: blocked, missing ${missing:-?}"
        blocked=$((blocked + 1))
    fi
done
rm -rf "$BLD"

echo "[demo] step 3: bundled analysis scripts"
python3 /ws/src/uvms/docker/run_scripts.py "$SRC/uvms_kinematic_ctrl/scripts" || pass=0

echo "[demo] $blocked/6 controller packages blocked by private dependencies (paper method not runnable)"
if [ "$pass" = 1 ]; then echo "[demo] RESULT: PASS (plumbing only)"; else echo "[demo] RESULT: FAIL"; fi
[ "$pass" = 1 ]
