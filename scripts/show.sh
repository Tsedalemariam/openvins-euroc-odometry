set -m
export DISPLAY=:1 LIBGL_ALWAYS_SOFTWARE=1
source /opt/ros/humble/setup.bash
source /root/ov_ws/install/setup.bash
ros2 launch ov_msckf subscribe.launch.py config:=euroc_mav use_stereo:=false max_cameras:=1 rviz_enable:=true > /data/show.log 2>&1 &
OV=$!
sleep 30
ros2 bag play /data/V1_01_bag --rate 0.15
echo "Finished. You have 60 seconds to show the final path."
sleep 60
grep "dist = " /data/show.log | tail -1 | sed 's/.*p_IinG/p_IinG/'
kill -INT -$OV; wait $OV
