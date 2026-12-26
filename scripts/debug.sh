set -m
source /opt/ros/humble/setup.bash
source /root/ov_ws/install/setup.bash
ros2 launch ov_msckf subscribe.launch.py config:=euroc_mav use_stereo:=false max_cameras:=1 verbosity:=DEBUG > /data/debug.log 2>&1 &
OV=$!
sleep 10
timeout -s INT 60 ros2 bag play /data/V1_01_bag --rate 0.5 > /dev/null 2>&1
sleep 5
kill -INT -$OV; wait $OV
echo "== feature updates"
grep -E "MSCKF update|SLAM update" /data/debug.log | cut -c1-150 | awk 'NR%8==1' | head -40
echo "== settings"
grep -E "^(use_klt|num_pts|fast_threshold|min_px_dist|try_zupt|max_clones|max_slam|max_msckf_in_update)\b" /root/ov_ws/src/open_vins/config/euroc_mav/estimator_config.yaml
