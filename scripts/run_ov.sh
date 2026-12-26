set -m
source /opt/ros/humble/setup.bash
source /root/ov_ws/install/setup.bash
rm -rf /data/run1
ros2 launch ov_msckf subscribe.launch.py config:=euroc_mav use_stereo:=false max_cameras:=1 > /data/run1.log 2>&1 &
OV=$!
ros2 bag record -o /data/run1 /ov_msckf/poseimu > /data/record1.log 2>&1 &
REC=$!
sleep 10
ros2 bag play /data/V1_01_bag --rate 0.5
sleep 10
kill -INT -$REC; wait $REC
kill -INT -$OV; wait $OV
echo "== RESULT"
ros2 bag info /data/run1
tail -15 /data/run1.log
ls /root/ov_ws/src/open_vins/ov_data/euroc_mav/ | grep V1_01
