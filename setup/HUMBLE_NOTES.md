# Running these projects on Ubuntu 22.04 + ROS 2 Humble

The code targets **Ubuntu 24.04 + ROS 2 Jazzy + Gazebo Harmonic**. If your laptop runs
**Ubuntu 22.04 + Humble**, these are the edits that matter. Say in the interview which one you
actually ran.

| Area | Jazzy (as shipped) | Humble change |
|---|---|---|
| Gazebo | Harmonic, `ros-jazzy-ros-gz` | Fortress is the default pairing: `ros-humble-ros-gz` |
| Gazebo plugin file names | `gz-sim-diff-drive-system` etc. | `ignition-gazebo-diff-drive-system` (Fortress), class `ignition::gazebo::systems::DiffDrive` |
| Sensor frame tag | `<gz_frame_id>` | `<ignition_frame_id>` |
| Bridge message types | `gz.msgs.LaserScan` | `ignition.msgs.LaserScan` (Fortress) |
| Nav2 plugin names | `nav2_navfn_planner::NavfnPlanner`, `nav2_behaviors::Spin` | `nav2_navfn_planner/NavfnPlanner`, `nav2_behaviors/Spin` |
| Nav2 controller params | `progress_checker_plugins: [...]` (list) | `progress_checker_plugin: "..."` (single) |
| bt_navigator | `navigators:` block | remove it; Humble uses `plugin_lib_names` |
| slam_toolbox | lifecycle node (upstream launch file handles it) | plain node, same launch file name |
| micro-ROS firmware | `board_microros_distro = jazzy`, `rclc_timer_init_default2(...)` | `humble`, `rclc_timer_init_default(&t, &support, period, cb)` |
| rosbag2 default storage | MCAP | SQLite3 (`-s mcap` needs `ros-humble-rosbag2-storage-mcap`) |
| Python | 3.12 | 3.10 |

Nothing in the ROS-free cores (`frontier_utils`, `drift_metrics`, `dead_reckoning`,
`avoidance_logic`) or in the FPGA project depends on the distro.
