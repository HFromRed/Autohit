#!/usr/bin/env bash
# 启动器：加载 ROS 2 环境并用带 ROS 模块的系统 Python 运行摄像头节点。
# 用法：bash camrause.sh    （或 ./camrause.sh）

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. 加载 ROS 2 环境（否则 import rclpy / sensor_msgs / cv_bridge 会失败）
if [ -f /opt/ros/lyrical/setup.bash ]; then
    # shellcheck disable=SC1091
    source /opt/ros/lyrical/setup.bash
else
    echo "[错误] 未找到 /opt/ros/lyrical/setup.bash，请确认 ROS 发行版名称" >&2
    exit 1
fi

# 2. 用系统 Python（已装 ROS 的 rclpy/cv_bridge 和 opencv），而不是默认的 3.13
PY=/usr/bin/python3
if [ ! -x "$PY" ]; then
    echo "[错误] 未找到 $PY" >&2
    exit 1
fi

# 3. 运行真正的 Python 节点
exec "$PY" "$SCRIPT_DIR/camrause.py" "$@"
