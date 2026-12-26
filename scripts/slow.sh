set -m
source /opt/ros/humble/setup.bash
source /root/ov_ws/install/setup.bash
ros2 launch ov_msckf subscribe.launch.py config:=euroc_mav use_stereo:=false max_cameras:=1 verbosity:=DEBUG > /data/slow.log 2>&1 &
OV=$!
python3 /data/count.py > /data/count.log 2>&1 &
C=$!
sleep 10
timeout -s INT 200 ros2 bag play /data/V1_01_bag --rate 0.2 > /dev/null 2>&1
sleep 5
kill -INT -$C; wait $C
kill -INT -$OV; wait $OV
echo "== delivery"; cat /data/count.log
echo "== final distance"; grep "dist = " /data/slow.log | tail -1 | cut -c1-160
echo "== SLAM update lines"; grep -c "SLAM update" /data/slow.log
