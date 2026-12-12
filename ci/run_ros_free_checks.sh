#!/usr/bin/env bash
# Runs the ROS-free half of ci/github-actions-ci.yml (unit-tests + verilog-sim jobs) against the
# five project repos checked out next to this one:
#   ../exploration_amr ../lidar_imu_sensor ../gps_spoofing_detection
#   ../microros-obstacle-rover ../fpga_dvs_event_processing
# Needs: python3 + pytest numpy scipy matplotlib, iverilog. The colcon job needs ROS 2 Jazzy.
set -uo pipefail
cd "$(dirname "$0")/../.."
fail=0
run() {  # run <label> <dir> <cmd...>
  local label=$1 dir=$2; shift 2
  printf "%-44s" "$label"
  if out=$(cd "$dir" && "$@" 2>&1); then
    echo "PASS  $(echo "$out" | grep -E 'passed|PASS' | tail -1 | sed 's/^ *//')"
  else
    echo "FAIL"; echo "$out" | tail -5; fail=1
  fi
}
echo "== job: unit-tests (pytest, ROS-free cores)"
run "exploration_amr / amr_exploration"        exploration_amr/robot_ws/src/amr_exploration            python3 -m pytest -q test/
run "lidar_imu_sensor / amr_fusion"            lidar_imu_sensor/robot_ws/src/amr_fusion                python3 -m pytest -q test/
run "gps_spoofing_detection / spoof detection" gps_spoofing_detection/drone_ws/src/drone_spoof_detection python3 -m pytest -q test/
run "microros-obstacle-rover / rover_avoidance" microros-obstacle-rover/rover_ws/src/rover_avoidance    python3 -m pytest -q test/
run "fpga_dvs_event_processing / host"         fpga_dvs_event_processing/host                           python3 -m pytest -q
echo "== job: verilog-sim (Icarus testbenches)"
printf "%-44s" "fpga_dvs_event_processing / make sim"
if log=$(cd fpga_dvs_event_processing && make sim 2>&1) && ! grep -q FAIL <<<"$log"; then
  echo "PASS  $(grep -c '^PASS' <<<"$log") testbench checks passed"
else echo "FAIL"; fail=1; fi
echo "== job: colcon-build: skipped here (needs ROS 2 Jazzy / osrf/ros:jazzy-desktop)"
[ $fail -eq 0 ] && echo "ALL ROS-FREE CHECKS PASSED" || echo "SOME CHECKS FAILED"
exit $fail
