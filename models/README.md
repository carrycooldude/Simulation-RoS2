# Edge Impulse model exports

The two files in this directory were exported from the workshop Edge Impulse project and copied from the user's Downloads folder. They are separate Linux ARM64 deployment variants:

- `demo-ros2-ventunoq-simulation-linux-aarch64-qnn-v1-impulse.eim`
- `demo-ros2-ventunoq-simulation-linux-aarch64-v3-impulse.eim`

Use one artifact at a time. The filename identifies the export variant; confirm compatibility with the installed Edge Impulse ROS runtime on the VENTUNO Q and check the detector log for a successful model load before teaching. The artifact name alone does not prove that inference is using the NPU.

The model can run without an Edge Impulse Studio login once it is staged on the board. Keep Studio credentials and API keys out of this repository.

SHA-256 values are listed in `SHA256SUMS`. They were computed from the exported downloads before copying; the normalized repository filenames drop the browser's `#1` duplicate-download suffix.
