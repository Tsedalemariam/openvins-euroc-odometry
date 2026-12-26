set -e
source /opt/ros/humble/setup.bash
mkdir -p /data/results && cd /data/results
python3 - << 'PY'
import rosbag2_py
from rclpy.serialization import deserialize_message
from geometry_msgs.msg import PoseWithCovarianceStamped as P
r = rosbag2_py.SequentialReader()
r.open(rosbag2_py.StorageOptions(uri='/data/run2', storage_id='sqlite3'), rosbag2_py.ConverterOptions('cdr', 'cdr'))
with open('est.tum', 'w') as f:
    while r.has_next():
        _, data, _ = r.read_next()
        m = deserialize_message(data, P)
        p, q, s = m.pose.pose.position, m.pose.pose.orientation, m.header.stamp
        f.write(f'{s.sec}.{s.nanosec:09d} {p.x} {p.y} {p.z} {q.x} {q.y} {q.z} {q.w}\n')
PY
grep -v '^#' /root/ov_ws/src/open_vins/ov_data/euroc_mav/V1_01_easy.txt | awk '{print $1,$2,$3,$4,$5,$6,$7,$8}' > gt.tum
apt-get install -y -qq python3-pip > /dev/null
pip install -q evo
evo_config set plot_backend Agg > /dev/null
rm -f *.png
for r in trans_part angle_deg; do
  echo "===== ATE $r"; evo_ape tum gt.tum est.tum -a -r $r
  echo "===== RPE $r (8 m)"; evo_rpe tum gt.tum est.tum -a -r $r --delta 8 --delta_unit m --all_pairs
done
evo_traj tum est.tum --ref gt.tum -a --plot_mode xy --save_plot trajectory.png
ls
