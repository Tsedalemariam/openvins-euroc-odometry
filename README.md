# OpenVINS on EuRoC V1_01_easy (monocular + IMU)

## Setup
- MacBook Air, Intel i5-4278U, 8 GB RAM, no discrete GPU used, macOS 11.7.11
- Docker 24.0.5 (2 CPUs, 4.8 GiB), Ubuntu 22.04, ROS 2 Humble
- Code: https://github.com/rpng/open_vins, latest commit of 30 November 2025
- Data: V1_01_easy from the unofficial mirror https://huggingface.co/datasets/pepijn223/euroc-mirror (downloaded 26 December 2026)
- Changes from defaults: use_stereo=false, max_cameras=1, bag playback rate 0.2

## Reproduce
1. In a ROS 2 Humble container with a host folder mounted at /data, install libeigen3-dev, libboost-all-dev and libceres-dev.
2. Clone OpenVINS into /root/ov_ws/src and build: `colcon build --packages-up-to ov_msckf ov_eval --cmake-args -DCMAKE_BUILD_TYPE=Release`
3. Unzip the dataset to /data/V1_01, copy scripts/* to /data, and run `python3 /data/make_bag.py`
4. Run `bash /data/run_ov2.sh`
5. Run `bash /data/eval.sh`, then `pip install "numpy<1.25"`, run eval.sh again, then `python3 /data/plot.py`
   (eval.sh stops at the evo trajectory plot because of a Matplotlib clash; plot.py replaces it.)

## Results (RMSE)
- ATE: 0.256 m, 2.661 deg
- RPE over 8 m: 0.244 m, 0.820 deg
- ATE for the first 128 s only (diagnostic): 0.105 m

## Screen recording
https://drive.google.com/file/d/1EMpQT-QlFj4vDGq5_D3sPRWLWeEfUcJV/view?usp=drivesdk
## Part 5 video
https://drive.google.com/file/d/1TW1MUoVu0kfXefCmzR2b7iIewU7Tgoh-/view?usp=drivesdk
