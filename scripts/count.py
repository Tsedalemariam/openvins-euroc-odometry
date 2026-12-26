import rclpy, signal
from rclpy.qos import qos_profile_sensor_data, QoSProfile
from sensor_msgs.msg import Image, Imu
rclpy.init()
node = rclpy.create_node('counter')
seen = {'imu': [], 'cam': []}
def add(k): return lambda m: seen[k].append(m.header.stamp.sec + m.header.stamp.nanosec * 1e-9)
q = QoSProfile(depth=2000, reliability=qos_profile_sensor_data.reliability)
node.create_subscription(Imu, '/imu0', add('imu'), q)
node.create_subscription(Image, '/cam0/image_raw', add('cam'), q)
try: rclpy.spin(node)
except KeyboardInterrupt: pass
for k, t in seen.items():
    gaps = [b - a for a, b in zip(t, t[1:])]
    if gaps: print(k, len(t), 'received, span %.1f s, largest gap %.3f s' % (t[-1] - t[0], max(gaps)))
