import csv, array, cv2
from rclpy.serialization import serialize_message
from sensor_msgs.msg import Image, Imu
import rosbag2_py

root = '/data/V1_01/mav0'

def rows(path):
    with open(path) as f:
        return [r for r in csv.reader(f) if r and not r[0].startswith('#')]

events = [(int(r[0]), 'cam', r) for r in rows(root + '/cam0/data.csv')]
events += [(int(r[0]), 'imu', r) for r in rows(root + '/imu0/data.csv')]
events.sort(key=lambda e: e[0])

writer = rosbag2_py.SequentialWriter()
writer.open(rosbag2_py.StorageOptions(uri='/data/V1_01_bag', storage_id='sqlite3'),
            rosbag2_py.ConverterOptions('cdr', 'cdr'))
for name, kind in [('/cam0/image_raw', 'sensor_msgs/msg/Image'), ('/imu0', 'sensor_msgs/msg/Imu')]:
    writer.create_topic(rosbag2_py.TopicMetadata(name=name, type=kind, serialization_format='cdr'))

for t, kind, r in events:
    if kind == 'cam':
        img = cv2.imread(root + '/cam0/data/' + r[1].strip(), cv2.IMREAD_GRAYSCALE)
        m = Image(height=img.shape[0], width=img.shape[1], encoding='mono8', step=img.shape[1])
        m.data = array.array('B', img.tobytes())
        topic = '/cam0/image_raw'
    else:
        m = Imu()
        w, a = m.angular_velocity, m.linear_acceleration
        w.x, w.y, w.z, a.x, a.y, a.z = map(float, r[1:7])
        topic = '/imu0'
    m.header.stamp.sec, m.header.stamp.nanosec = divmod(t, 1000000000)
    m.header.frame_id = 'cam0' if kind == 'cam' else 'imu0'
    writer.write(topic, serialize_message(m), t)
print('done', len(events))
